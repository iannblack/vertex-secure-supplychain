PROJECT_ID?=your-gcp-project
REGION?=us-central1
REPO?=mlops-secure
IMAGE=$(REGION)-docker.pkg.dev/$(PROJECT_ID)/$(REPO)/trainer:dev

build:
	docker build -t $(IMAGE) .

push:
	gcloud auth configure-docker $(REGION)-docker.pkg.dev -q
	docker push $(IMAGE)

train-local:
	python src/train.py
