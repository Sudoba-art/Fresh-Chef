# Fresh-Chef – AI Recipe Web App (2026)

A Flask web app that generates recipes from the ingredients you already have, to help reduce food waste.

## Features

- Detect ingredients from a photo of your fridge
- Add ingredients manually and keep a pantry (SQLite)
- Generate recipes with AI, with dish photos from Pexels
- Cooking mode with step-by-step navigation and optional voice commands
- Save favorite recipes
- Ask an AI chef about the current recipe

## Tools

Python, Flask, SQLAlchemy, SQLite, Groq API, Pexels API, HTML/CSS/JavaScript, Docker

## Setup

```bash
python -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env           # then add your Groq and Pexels API keys
python run.py
```

Open http://localhost:5051/

## Run with Docker

```bash
docker build -t fresh-chef .
docker run -p 5051:5051 --env-file .env fresh-chef
```

## Project structure

```
app/
  routes/      web routes and API endpoints
  services/    AI, recipes and image upload
  models/      database models
  utils/       prompts and validators
  templates/   HTML pages
  static/      CSS and JavaScript
run.py
```

## Note

If photo detection is unavailable, the app can return a default list of ingredients, so check the detected items before generating recipes.
