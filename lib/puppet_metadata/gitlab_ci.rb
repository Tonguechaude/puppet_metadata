# frozen_string_literal: true

module PuppetMetadata
  # Render the test matrices as a GitLab child pipeline. Every job only sets
  # variables and extends a template job defined by the module.
  class GitlabCi
    attr_reader :metadata, :options

    # @param [PuppetMetadata::Metadata] metadata
    # @param [Hash] options
    def initialize(metadata, options)
      @metadata = metadata
      @options  = options
    end

    # @param [Date] at
    #   The date used to exclude EOL operating systems
    # @return [Hash[String, Any]] The pipeline, ready to be dumped as YAML
    def pipeline(at = nil)
      matrix = metadata.test_matrix(options)
      pipeline = {}
      pipeline['include'] = options[:includes].map { |path| { 'local' => path } } if options[:includes]&.any?

      matrix.unit.each do |entry|
        name = "Unit #{matrix.label(entry[:requirement])} #{entry[:puppet]} (Ruby #{entry[:ruby]})"
        pipeline[name] = job(options[:unit_template] || '.puppet-unit', {
                               'RUBY_VERSION' => entry[:ruby],
                               "#{entry[:requirement].upcase}_GEM_VERSION" => "~> #{entry[:puppet]}.0",
                             })
      end

      matrix.beaker(at).each do |entry|
        pipeline[entry[:name]] = job(options[:beaker_template] || '.puppet-beaker', entry[:env])
      end

      pipeline
    end

    private

    def job(template, variables)
      { 'extends' => template, 'variables' => variables }
    end
  end
end
