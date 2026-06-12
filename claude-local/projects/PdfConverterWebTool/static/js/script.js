document.addEventListener('DOMContentLoaded', () => {
    const form = document.getElementById('uploadForm');
    const messageDiv = document.getElementById('message');
    const downloadArea = document.getElementById('downloadArea');
    const downloadLink = document.getElementById('downloadLink');
    const convertButton = document.getElementById('convertButton');

    form.addEventListener('submit', async (e) => {
        e.preventDefault();

        const fileInput = document.getElementById('fileInput');
        const file = fileInput.files[0];

        if (!file) {
            displayMessage('Please select a file first.', 'error');
            return;
        }

        // UI State Update: Start conversion process
        displayMessage('Uploading and converting file... Please wait.', 'info');
        downloadArea.classList.add('hidden');
        convertButton.disabled = true;
        convertButton.textContent = 'Converting...';

        const formData = new FormData();
        formData.append('file', file);

        try {
            const response = await fetch('/convert', {
                method: 'POST',
                body: formData
            });

            if (response.ok) {
                // Successful conversion: Handle file download
                const blob = await response.blob();
                const url = window.URL.createObjectURL(blob);
                
                // Reset the download link and set the new URL
                downloadLink.href = url;
                downloadLink.setAttribute('download', 'converted_document.pdf'); // Use a default name
                
                displayMessage('Conversion successful! Download your PDF.', 'success');
                downloadArea.classList.remove('hidden');
                
            } else {
                // Error handling (e.g., invalid file type, server error)
                // Attempt to read JSON error message, fallback to text
                try {
                    const errorData = await response.json();
                    displayMessage(`Error: ${errorData.error || errorData.message || 'Could not convert file.'}`, 'error');
                } catch (e) {
                    displayMessage(`Error: Server responded with status ${response.status}. Please check the console for details.`, 'error');
                }
            }
        } catch (error) {
            console.error('Fetch error:', error);
            displayMessage('A network error occurred. Please ensure the server is running and accessible.', 'error');
        } finally {
            // Reset UI state
            convertButton.disabled = false;
            convertButton.textContent = 'Convert to PDF';
        }
    });

    /**
     * Displays a message in the designated message div.
     * @param {string} message - The text to display.
     * @param {('success'|'error'|'info')} type - The type of message for styling.
     */
    function displayMessage(message, type) {
        messageDiv.textContent = message;
        messageDiv.className = `message ${type}`;
        messageDiv.classList.remove('hidden');
    }
});
