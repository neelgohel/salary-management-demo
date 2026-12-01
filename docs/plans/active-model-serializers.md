# ActiveModelSerializers implementation plan

- [x] Add the ActiveModelSerializers dependency and use its serializable resource API in the shared success response helper.
- [x] Define explicit serializers for every Active Record model, excluding credential and token-revocation internals from API representations.
- [x] Return the employee collection from the existing authenticated index action through the shared serializer path.
- [x] Add focused specs for each model's serialized attributes, collection responses, and sensitive employee-field exclusion.
- [x] Configure SimpleCov to track all application Ruby source files and fail RSpec unless line coverage is 100%.
- [x] Cover the application job and mailer base-class configuration.

## Verification

- `bundle exec rspec`: all examples pass; 100% application line coverage.
- RuboCop passed for the coverage configuration and serializer specs.
