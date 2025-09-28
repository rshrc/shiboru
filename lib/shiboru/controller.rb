# frozen_string_literal: true

module Shiboru
  module Controller
    # Usage: render json: api_index(User, params, serializer: UserSerializer)
    def api_index(model, params, serializer: nil, serializer_opts: {})
      filter_klass = Shiboru::Registry.for_model(model)
      raise ArgumentError, "No FilterSet found for #{model.name} (expected #{model.name}Filter)" unless filter_klass

      payload = filter_klass.new(model.all, params).call
      records = payload["results"]

      payload["results"] =
        if serializer
          ActiveModelSerializers::SerializableResource.new(records, each_serializer: serializer,
                                                                    **serializer_opts).as_json
        else
          records.as_json
        end

      payload
    end
  end
end
