module PuppetMetadata
  class GithubActions
    attr_reader :metadata, :options

    # @param [PuppetMetadata::Metadata] metadata
    # @param [Hash] options
    def initialize(metadata, options)
      @metadata = metadata
      @options  = options
    end

    # @param [Date] at
    #   The date when to generate the outputs. This affects the acceptance test
    #   matrix, which excludes EOL operating systems. Its primary purpose is
    #   reliable (unit) tests which don't break over time.
    # @return [Hash[Symbol, Any]] The outputs for Github Actions
    def outputs(at = nil)
      matrix = TestMatrix.new(metadata, options, warner: method(:warn_skipped))
      {
        puppet_unit_test_matrix: matrix.unit.map { |entry| entry.except(:requirement) },
        puppet_beaker_test_matrix: matrix.beaker(at),
      }
    end

    private

    def warn_skipped(message)
      if ENV.key?('GITHUB_ACTIONS')
        # TODO: determine file and position within the file
        puts "::warning file=metadata.json::#{message}"
      else
        warn message
      end
    end
  end
end
