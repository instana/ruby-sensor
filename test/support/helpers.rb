# frozen_string_literal: true

# (c) Copyright IBM Corp. 2021
# (c) Copyright Instana Inc. 2021

module Instana
  module TestHelpers
    # Used to reset the gem to boot state.  It clears out any queued and/or staged
    # traces and resets the tracer to no active trace.
    #
    def clear_all!
      ::Instana.processor.clear!
      ::Instana.tracer.clear!
      nil
    end

    def disable_redis_instrumentation
      ::Instana.config[:redis][:enabled] = false
    end

    def enable_redis_instrumentation
      ::Instana.config[:redis][:enabled] = true
    end

    def validate_sdk_span(json_span, sdk_hash = {}, errored = false, _ec = 1)
      assert_equal :sdk, json_span[:n]
      assert json_span.key?(:k)
      assert json_span.key?(:d)
      assert json_span.key?(:ts)

      sdk_hash.each do |k, v|
        assert_equal v, json_span[:data][:sdk][k]
      end

      return unless errored

      assert_equal true, json_span[:error]
      assert_equal 1, json_span[:ec]
    end

    def find_spans_by_name(spans, name)
      spans.select do |span|
        (span[:n] == :sdk && span[:data][:sdk][:name] == name) || span[:n] == name
      end.tap do |result|
        raise StandardError, "No SDK spans (#{name}) could be found" if result.empty?
      end
    end

    def find_first_span_by_name(spans, name)
      span = spans.find do |candidate|
        case candidate[:n]
        when :sdk
          candidate[:data][:sdk][:name] == name
        when name
          return span
        else
          next # not the span we are looking for
        end
      end
      raise StandardError, "Span (#{name}) not found" unless span

      span
    end

    def find_span_by_id(spans, id)
      span = spans.find { |candidate| candidate[:s] == id }
      raise StandardError, "Span with id (#{id}) not found" unless span

      span
    end

    # Finds the first span in +spans+ for which +block+ returns true
    #
    #     ar_span = find_first_span_by_qualifier(ar_spans) do |span|
    #       span[:data][:activerecord][:sql] == sql
    #     end
    #
    # This helper will raise an exception if no span evaluates to true against he provided block.
    #
    # +spans+: +Array+ of spans to search
    # +block+: The Ruby block to evaluate against each span
    def find_first_span_by_qualifier(spans, &block)
      span = spans.find(&block)
      raise StandardError, 'Span with qualifier not found' unless span

      span
    end
  end
end
