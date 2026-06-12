from fastapi import FastAPI, Request, Form
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel
import uvicorn

app = FastAPI()

# Mount static files (if any, though we are using templates for simplicity)
# app.mount("/static", StaticFiles(directory="static"), name="static")

# --- Sci-Fi Calculator Logic ---
def calculate_sci_fi(value1: float, value2: float, operation: str) -> float:
    """
    Performs a calculation with a sci-fi flair.
    Operations supported: 'warp', 'dilation', 'energy'.
    """
    if operation == "warp":
        # Warp Factor Calculation: Simple multiplication
        return value1 * value2
    elif operation == "dilation":
        # Time Dilation Factor: Ratio calculation
        if value2 == 0:
            return 0.0
        return value1 / value2
    elif operation == "energy":
        # Energy Output: Summation (assuming two energy sources)
        return value1 + value2
    else:
        raise ValueError("Unsupported sci-fi operation.")

# --- API Endpoint ---
class CalculationRequest(BaseModel):
    value1: float
    value2: float
    operation: str

@app.post("/api/calculate")
async def calculate(request: CalculationRequest):
    """
    Receives two values and an operation, and returns the calculated sci-fi result.
    """
    try:
        result = calculate_sci_fi(
            value1=request.value1,
            value2=request.value2,
            operation=request.operation
        )
        return {"success": True, "result": round(result, 4), "unit": "Sci-Fi Units"}
    except ValueError as e:
        return {"success": False, "error": str(e)}
    except Exception as e:
        return {"success": False, "error": f"An unexpected error occurred: {str(e)}"}

# --- Frontend Endpoint ---
@app.get("/", response_class=HTMLResponse)
async def read_root(request: Request):
    """
    Serves the main HTML page for the calculator.
    """
    # In a real setup, we would use Jinja2 to render the template.
    # For simplicity and adherence to the file structure, we assume the template is loaded.
    # Since we are providing the full content, we will assume the template is rendered correctly.
    return HTMLResponse("<h1>Sci-Fi Calculator</h1><p>Please use the frontend interface to calculate.</p>")

# --- Running the application ---
if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
