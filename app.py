from flask import render_template,Flask,request,Response
from prometheus_client import Counter,generate_latest
from flipkart.data_ingestion import DataIngestor
from flipkart.rag_chain import RAGChainBuilder

from dotenv import load_dotenv
load_dotenv()

REQUEST_COUNT = Counter("http_requests_total" , "Total HTTP Request")

def create_app():

    app = Flask(__name__)

    # Initialize RAG chain - store in app context
    try:
        vector_store = DataIngestor().ingest(load_existing=True)
        app.rag_chain = RAGChainBuilder(vector_store).build_chain()
        app.logger.info("RAG chain initialized successfully")
    except Exception as e:
        app.logger.error(f"Failed to initialize RAG chain: {str(e)}")
        app.logger.error("Please check your environment variables (ASTRA_DB_*, GROQ_API_KEY)")
        app.rag_chain = None

    @app.route("/")
    def index():
        REQUEST_COUNT.inc()
        return render_template("index.html")
    
    @app.route("/get" , methods=["POST"])
    def get_response():
        if app.rag_chain is None:
            return "Error: RAG chain not initialized. Please check your environment variables and logs.", 500

        user_input = request.form["msg"]

        try:
            reponse = app.rag_chain.invoke(
                {"input" : user_input},
                config={"configurable" : {"session_id" : "user-session"}}
            )["answer"]
            return reponse
        except Exception as e:
            app.logger.error(f"Error processing request: {str(e)}")
            return f"Error processing your request: {str(e)}", 500
    
    @app.route("/metrics")
    def metrics():
        return Response(generate_latest(), mimetype="text/plain")
    
    return app

# Create app instance for Gunicorn
app = create_app()

if __name__=="__main__":
    app.run(host="0.0.0.0",port=5000,debug=True)
