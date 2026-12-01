# ActiveModelSerializers prompt and reply

## User prompt

Act as a senior qa developer, Add Serializer for all models and use those serializers in controller responses. Use ActiveModel::Serializer.

Ensure 100% tests are covered and code is dry.

Save the plan to docs/plans.
Also save this prompt and reply chat as an md file to docs/dev-prompts [Untitled-1](untitled:Untitled-1#L1-L6)

## Attached implementation hint

```ruby
default_serializer = "#{controller_name.classify}Serializer".constantize rescue nil
data = (default_serializer || serializer).serialize(data) if default_serializer || serializer
```

## Assistant reply

Added ActiveModelSerializers serializers for all six Active Record models and routed successful resource responses through the shared serializer helper. The employee index now returns serialized employee records; sensitive authentication and token-revocation fields are excluded.

Added focused serializer and request specs, documented the implementation plan in `docs/plans/active-model-serializers.md`, and saved this prompt and reply in `docs/dev-prompts/active-model-serializers.md`.

Validation: `bundle exec rspec` passes with 57 examples, 0 failures, and 100% line coverage.
