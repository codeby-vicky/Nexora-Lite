from flask import Flask, render_template, request, jsonify, send_file
import os
import io
import logging

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')

app = Flask(__name__)

@app.route('/')
def index():
    """Renders the main index page."""
    logging.info("Index page accessed.")
    return render_template('index.html')

@app.route('/cd/<path:target>')
def change_directory(target):
    """
    Simulates changing directory and provides a message based on the target path.
    In a real application, this would list directory contents.
    """
    if not target:
        return "Please specify a directory path for the 'cd' command.", 400
    
    # Basic validation/simulation
    # We assume the path is relative to some root directory for simplicity
    
    # Check if the path looks like a directory (simple check)
    if '..' in target or target.startswith('.'):
        logging.warning(f"Attempted navigation to restricted path: {target}")
        return f"Attempting to navigate up or to a hidden directory: {target}. (Navigation logic needs refinement.)", 200
    
    logging.info(f"Directory change simulated to: {target}")
    return f"Successfully navigated to directory: {target}. (Directory listing logic needs implementation.)", 200


@app.route('/convert', methods=['POST'])
def convert_file():
    """Handles file upload and conversion logic (placeholder)."""
    if 'file' not in request.files:
        logging.error("Conversion attempt failed: No file part received.")
        return jsonify({"error": "No file part provided in the request."}), 400
    
    file = request.files['file']
    if file.filename == '':
        logging.error("Conversion attempt failed: No file selected.")
        return jsonify({"error": "Please select a file to convert."}), 400
    
    # Basic file type validation (only accepting .docx for simulation)
    if not file.filename.lower().endswith('.docx'):
        logging.warning(f"Conversion attempt failed: Invalid file type for {file.filename}")
        return jsonify({"error": "Invalid file type. Please upload a Microsoft Word document (.docx)."}), 400
    
    if file:
        try:
            # --- Conversion Logic Simulation ---
            # In a real application, you would process the file here (e.g., using python-docx and pdfkit)
            
            # For now, we simulate success by creating a dummy PDF blob
            dummy_pdf_content = b"%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n3 0 obj\n<< /Type /Page /MediaBox [0 0 612 792] /Contents 4 0 R >>\nendobj\n4 0 obj\n<< /Length 66 >>\nstream\nBT\nBT\nET\endstream}data\nendobj"
            
            # Use io.BytesIO to simulate the file content in memory
            pdf_io = io.BytesIO(dummy_pdf_content)
            
            logging.info(f"Successfully simulated conversion for file: {file.filename}")
            
            # Return the file blob with appropriate headers
            return send_file(
                pdf_io, 
                mimetype='application/pdf', 
                as_attachment=True, 
                download_name='converted_document.pdf'
            )
        except Exception as e:
            logging.error(f"An unexpected error occurred during conversion: {e}")
            return jsonify({"error": f"Internal server error during conversion: {str(e)}"}), 500

if __name__ == '__main__':
    # Running with debug=True is useful during development
    app.run(debug=True)
