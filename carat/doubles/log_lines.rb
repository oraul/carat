module Carat
  module Doubles
    # The lines of a container's logs a test or the key benchmark pushes
    # into a log page: line i of a Rails-style stream, one in five long
    # (an error with a request id and a long message that wraps over
    # several rows), the others short or medium, so a page of 10000 of them
    # is a page with long lines, and the word ERROR in the long ones only,
    # one line in five, which a search finds. The same text for the same
    # i, so a budget measured on it holds.
    module LogLines
      # The text of line i.
      #: (Integer) -> String
      def self.line(i)
        stamp = "2026-12-09T08:14:#{(i % 60).to_s.rjust(2, "0")}.#{(i % 1000).to_s.rjust(6, "0")}"
        id = "[0b7e4d19-3a2c-4f81-b6e5-d29c7a#{(i % 100000).to_s.rjust(6, "0")}]"
        kind = i % 5
        if kind == 0
          "E, [#{stamp} #1] ERROR -- : #{id} PaymentGateway::TimeoutError (gateway did not answer within 1000ms: POST /v2/charges idempotency_key=ord-#{i}-1 attempt=3/3) #{"detail " * 20}"
        elsif kind == 1
          "I, [#{stamp} #1]  INFO -- : #{id} Completed 200 OK in #{i % 90}ms"
        else
          "I, [#{stamp} #1]  INFO -- : #{id} Started GET /api/v1/orders/#{i} for 203.0.113.42 (ActiveRecord: 3.2ms)"
        end
      end
    end
  end
end
