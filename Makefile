DEVICE ?= iPhone 18 Pro

.PHONY: project build test assets

# Regenerate the Xcode project from project.yml.
project:
	xcodegen generate

build:
	xcodebuild build -scheme Tend -destination 'platform=iOS Simulator,name=$(DEVICE)' -quiet

# Unit tests (Swift Testing).
test:
	xcodebuild test -scheme Tend -destination 'platform=iOS Simulator,name=$(DEVICE)' -quiet

# Regenerate colour sets and the app icon.
assets:
	python3 scripts/make_colors.py
	swift scripts/make_icon.swift
