.PHONY: venv install test quality upgrade clean sterile dist release

venv: .venv
.venv:
	uv venv -p 3.12 --prompt "linklint"

install: .venv
	uv pip install -e .[dev]

test:
	tox -qe py312-sphinx8,coverage

quality:
	ty check
	ruff check
	ruff format
	actionlint
	prek run --all-files

# Only take hook versions released more than 10 days ago.
# https://blog.yossarian.net/2025/11/21/We-should-all-be-using-dependency-cooldowns
upgrade:
	prek update --cooldown-days 10

clean:
	rm -rf .coverage .coverage.* htmlcov tmp
	rm -rf build/ dist/ src/*.egg-info
	rm -rf __pycache__ */__pycache__

sterile: clean
	rm -rf .tox .*_cache .venv

dist:
	python -m build --sdist --wheel
	check-manifest

release:
	@echo "Update src/sphinx_linklint/__init__.py"
	@echo "Update README.rst"
	@echo "Tag in git: $ git tag -s -m "Version 1.2.3" 1.2.3"
	@echo "Push to GitHub: $ git push --follow-tags"
