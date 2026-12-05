# Build from the project root with:
# docker build -f smart_course_registration_chatbot_server/Dockerfile .

# Build stage
FROM dart:3.8.0 AS build

# Create a minimal workspace that preserves locked server dependency versions.
WORKDIR /app
COPY pubspec.lock .
COPY smart_course_registration_chatbot_server smart_course_registration_chatbot_server
RUN printf '%s\n' \
  'name: _' \
  'environment:' \
  '  sdk: ^3.8.0' \
  'workspace:' \
  '  - smart_course_registration_chatbot_server' \
  > pubspec.yaml
RUN dart pub get

# Compile the server executable.
WORKDIR /app/smart_course_registration_chatbot_server
RUN dart compile exe bin/main.dart -o bin/server

# Add a fallback for the copy of possibly missing directories.
RUN mkdir -p config web migrations

# Final stage
FROM alpine:latest
WORKDIR /app

# Environment variables
ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

# Copy runtime dependencies
COPY --from=build /runtime/ /

# Copy compiled server executable
COPY --from=build /app/smart_course_registration_chatbot_server/bin/server server

# Copy configuration files and resources
COPY --from=build /app/smart_course_registration_chatbot_server/config/ config/
COPY --from=build /app/smart_course_registration_chatbot_server/web/ web/
COPY --from=build /app/smart_course_registration_chatbot_server/migrations/ migrations/

# Data read by the sample-data seed (AppSeed, enabled with SEED_DATA=true).
COPY --from=build /app/smart_course_registration_chatbot_server/data/pdf_curricula_draft.json data/pdf_curricula_draft.json
COPY --from=build /app/smart_course_registration_chatbot_server/scripts/seed_pdf_curricula.sql scripts/seed_pdf_curricula.sql

# This file is required to enable the endpoint log filter in Insights.
COPY --from=build /app/smart_course_registration_chatbot_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

# Expose ports
EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

# Define the entrypoint command
ENTRYPOINT ./server --mode=$runmode --server-id=$serverid --logging=$logging --role=$role
