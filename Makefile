.PHONY: up init down logs admin shell migrate makemigrations test lint format typecheck docs secrets check

# Run against the current lock and tools, even if the long-lived web service is stale.
run = docker compose run --rm --build -T
tool = $(run) --no-deps
docs_mount = --volume "$(CURDIR):/repo:ro"
# Linked worktrees have their own index but share objects with the main checkout.
gitleaks = docker run --rm --network none \
	--volume "$$(git rev-parse --absolute-git-dir):/src/.git:ro" \
	--volume "$$(git rev-parse --path-format=absolute --git-common-dir):/common:ro" \
	--env GIT_COMMON_DIR=/common \
	ghcr.io/gitleaks/gitleaks:v8.30.1@sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f \
	git --redact --no-banner
writer = --user "$$(id -u):$$(id -g)"

up: init
	docker compose up --build --detach --wait

init:
	@sh scripts/init-env

down:
	docker compose down

logs:
	docker compose logs --follow

admin:
	docker compose exec web python manage.py createsuperuser

shell:
	docker compose exec web python manage.py shell

migrate: init
	$(run) web python manage.py migrate

makemigrations: init
	$(run) $(writer) web python manage.py makemigrations

test: init
	$(run) web python manage.py test $(TESTS)

lint: init
	$(tool) web sh -ec 'ruff check . && ruff format --check .'

format: init
	$(tool) $(writer) --volume "$(CURDIR)/manage.py:/app/manage.py" web ruff format --no-cache .

typecheck: init
	$(tool) web mypy

docs: init
	$(tool) $(docs_mount) --workdir /repo web rumdl check --no-cache .

secrets:
	$(gitleaks) /src
	$(gitleaks) --pre-commit --staged /src

check: init
	$(run) $(docs_mount) web sh scripts/check /repo
