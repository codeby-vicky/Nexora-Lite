import os
from flask import Flask, render_template, request, send_file, redirect, url_for
from werkzeug.utils import secure_filename
import io
# Assuming a library like docx2pdf or similar is installed for actual conversion
# Since we cannot guarantee external dependencies, we will simulate the conversion process.

app = Flask(__name__)
app.config['UPLOAD_FOLDER'] = 'uploads/'
app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024  # 16 MB

# Ensure the upload directory exists
os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)

def convert_docx_to_pdf(docx_file_path):
    """
    Simulates the conversion of a DOCX file to PDF.
    In a real-world scenario, this function would use a library 
    (e.g., docx2pdf, or calling an external service/tool) 
    to perform the actual conversion.
    
    For this example, we will generate a dummy PDF content 
    to demonstrate the file handling flow.
    """
    print(f"Attempting to convert {docx_file_path} to PDF...")
    
    # --- START SIMULATION ---
    # In a real implementation, the conversion library would handle this.
    # We create a simple PDF-like byte stream for demonstration.
    dummy_pdf_content = b"%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n..."
    
    # Simulate successful conversion
    return io.BytesIO(dummy_pdf_content)
    # --- END SIMULATION ---


@app.route('/', methods=['GET'])
def index():
    """Renders the upload form."""
    return render_template('index.html')

@app.route('/convert', methods=['POST'])
def convert_file():
    """Handles file upload and conversion."""
    if 'file' not in request.files:
        return render_template('index.html', error="No file part in the request.")
    
    file = request.files['file']
    
    if file.filename == '':
        return render_template('index.html', error="No selected file.")
    
    if file and file.filename.endswith('.docx'):
        filename = secure_filename(file.filename)
        file_path = os.path.join(app.config['UPLOAD_FOLDER'], filename)
        file.save(file_path)
        
        try:
            # Perform the conversion
            pdf_bytes_io = convert_docx_to_pdf(file_path)
            
            # Clean up the uploaded DOCX file
            os.remove(file_path)
            
            # Send the resulting PDF file
            return send_file(
                pdf_bytes_io,
                mimetype='application/pdf',
                as_attachment=True,
                download_name=f"{filename.replace('.docx', '')}.pdf"
            )
        except Exception as e:
            print(f"Conversion error: {e}")
            return render_template('index.html', error=f"An error occurred during conversion: {str(e)}")
    else:
        return render_template('index.html', error="Invalid file type. Please upload a .docx file.")

if __name__ == '__main__':
    app.run(debug=True)
