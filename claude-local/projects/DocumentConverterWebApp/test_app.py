import unittest
import os
from app import app

class TestConverter(unittest.TestCase):

    def setUp(self):
        # Set up a test client
        self.app = app
        self.app.config['TESTING'] = True
        self.client = self.app.test_client()
        
        # Ensure the uploads directory is clean for testing
        self.upload_dir = 'uploads/'
        if os.path.exists(self.upload_dir):
            for filename in os.listdir(self.upload_dir):
                file_path = os.path.join(self.upload_dir, filename)
                if os.path.isfile(file_path):
                    os.remove(file_path)

    def tearDown(self):
        # Clean up any files created during testing
        pass

    def test_index_page(self):
        """Test if the index page loads correctly."""
        response = self.client.get('/')
        self.assertEqual(response.status_code, 200)
        self.assertIn(b'DOCX to PDF Converter', response.data)

    def test_upload_invalid_file(self):
        """Test handling of non-.docx files."""
        # Simulate uploading a text file
        dummy_file = self.client.storage.FileStorage(
            'test.txt', 
            b'This is not a docx file.', 
            'text/plain'
        )
        response = self.client.post('/convert', data={'file': dummy_file})
        self.assertIn(b'Invalid file type', response.data)
        self.assertEqual(response.status_code, 200) # Renders index with error

    def test_successful_conversion_flow(self):
        """Test the full upload and conversion process."""
        # Create a dummy DOCX file content (simulated)
        dummy_docx_content = b'This is a dummy docx file content.'
        dummy_file = self.client.storage.FileStorage(
            'test_document.docx', 
            dummy_docx_content, 
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
        )

        # Perform the POST request
        response = self.client.post(
            '/convert', 
            data={'file': dummy_file}, 
            content_type='multipart/form-data'
        )

        # Check if the response is a PDF file
        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.mimetype == 'application/pdf')
        
        # Check the downloaded filename
        self.assertEqual(response.get_data(as_text=True).decode('utf-8').strip(), 'PDF-1.4') # Checking for the simulated PDF header

if __name__ == '__main__':
    unittest.main()
