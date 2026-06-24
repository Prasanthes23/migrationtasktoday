.PHONY: up down logs demo candidate verify reset status

up:
	bash scripts/setup-demo.sh

demo: up

candidate:
	bash scripts/prepare-candidate-env.sh

verify:
	bash scripts/verify-candidate.sh

reset:
	docker compose down
	docker volume rm ci-jenkins-home ci-legacy-jenkins-home 2>/dev/null || true

down:
	docker compose down

logs:
	docker compose logs -f

status:
	@curl -sf http://localhost:8081/login >/dev/null && echo "Legacy  (8081): up" || echo "Legacy  (8081): down"
	@curl -sf http://localhost:8080/login >/dev/null && echo "Target  (8080): up" || echo "Target  (8080): down"
	@docker compose ps
