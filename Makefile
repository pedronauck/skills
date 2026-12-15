.DEFAULT_GOAL := help

PYTHON ?= python3
SKILL ?=
BUCKET ?=

FILTERS = $(if $(SKILL),--skill "$(SKILL)") $(if $(BUCKET),--bucket "$(BUCKET)")

.PHONY: help status check update link check-links test test-links test-upstream test-review test-rebase test-pr test-qa test-spec

help:
	@printf '%s\n' \
	  'make update                  Update verified upstream skills' \
	  'make check                   Check upstreams without changing the catalogue' \
	  'make status                  Show the offline inventory and local edits' \
	  'make update SKILL=context7    Update one skill and its dependencies' \
	  'make check BUCKET=curated     Check one bucket' \
	  'make link                    Refresh local Claude and Codex skill links' \
	  'make check-links             Check local links without changing them' \
	  'make test                    Run all repository suites' \
	  'make test-links              Test local skill discovery' \
	  'make test-upstream           Test the upstream updater' \
	  'make test-review             Test the deep-review pipeline' \
	  'make test-qa                 Test QA tracker migration and export' \
	  'make test-spec               Test peer review findings validation' \
	  'make test-rebase             Test conflict handling in temporary Git repositories' \
	  'make test-pr                 Run the bundled PR body checks'

status check update:
	@$(PYTHON) scripts/upstream-skills.py $@ $(FILTERS)

link:
	@bash scripts/postinstall.sh

check-links:
	@bash scripts/postinstall.sh --check

test: test-links test-upstream test-review test-rebase test-pr test-qa test-spec

test-spec:
	@$(PYTHON) -B -m unittest discover -s tests/spec_peer_review -v

test-qa:
	@$(PYTHON) -B -m unittest discover -s tests/qa_report -v

test-links:
	@$(PYTHON) -B -m unittest discover -s tests/skill_links -v

test-upstream:
	@$(PYTHON) -B -m unittest discover -s tests/upstream_skills -v

test-review:
	@$(PYTHON) -B -m unittest discover -s tests/deep_review -v

test-rebase:
	@$(PYTHON) -B -m unittest discover -s tests/git_rebase -v

test-pr:
	@$(PYTHON) -B skills/mine/pr-delivery/assets/check-pr-body.py --self-test
