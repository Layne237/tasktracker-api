.PHONY: install run test lint format build clean
PY := .venv/bin/python
PIP := .venv/bin/pip

install:	## create venv, install pinned deps and the package
	test -d .venv || python3.12 -m venv .venv
	$(PIP) install --quiet -r requirements.txt -r requirements-dev.txt
	$(PIP) install --quiet -e .

run:		## start the development server
	.venv/bin/flask --app app run --debug

test:		## tests with coverage gate (fails under 80%)
	$(PY) -m pytest --cov=app --cov-report=term-missing --cov-fail-under=80

lint:		## static checks, no modification
	.venv/bin/ruff check app tests
	.venv/bin/black --check app tests

format:		## rewrite files to the house style
	.venv/bin/black app tests
	.venv/bin/ruff check --fix app tests

build: lint test	## quality gates, then wheel in dist/
	rm -rf dist build *.egg-info
	$(PY) -m build --wheel
	ls -l dist/

clean:
	rm -rf .venv .pytest_cache .ruff_cache .coverage dist build *.egg-info
	find . -name __pycache__ -type d -exec rm -rf {} +
