FROM kimogi/copilot-sandbox:latest

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Install basic tools and Node.js repository
RUN apt-get update && apt-get install -y \
	locales \
	&& locale-gen en_US.UTF-8 \
	&& update-locale LANG=en_US.UTF-8

ENV LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8
