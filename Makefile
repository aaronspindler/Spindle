.PHONY: up init down check logs admin

up: init
	docker compose up --build --detach --wait

init:
	@sh scripts/init-env

down:
	docker compose down

check: init
	docker compose run --rm --build -T web sh scripts/check

logs:
	docker compose logs --follow

admin:
	docker compose exec web python manage.py createsuperuser
