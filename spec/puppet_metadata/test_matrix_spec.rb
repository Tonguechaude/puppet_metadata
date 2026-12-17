# frozen_string_literal: true

require 'spec_helper'

describe PuppetMetadata::TestMatrix do
  subject(:matrix) { described_class.new(parsed_metadata, {}, warner: ->(message) { messages << message }) }

  let(:parsed_metadata) { PuppetMetadata::Metadata.new(JSON.parse(JSON.dump(metadata))) }
  let(:messages) { [] }
  let(:requirements) do
    [
      { name: 'puppet', version_requirement: '>= 3.0.0 < 9.0.0' },
      { name: 'openvox', version_requirement: '>= 7.0.0 < 9.0.0' },
    ]
  end
  let(:metadata) do
    {
      author: 'federation',
      license: 'MIT',
      name: 'federation-voyager',
      version: '1.0.0',
      dependencies: [],
      summary: 'USS Voyager',
      source: 'https://example.com/federation/voyager',
      requirements: requirements,
      operatingsystem_support: [
        { operatingsystem: 'Archlinux' },
        { operatingsystem: 'CentOS', operatingsystemrelease: %w[7 8 9 10] },
        { operatingsystem: 'Debian', operatingsystemrelease: %w[9 10 11 12 13] },
      ],
    }
  end

  describe '#unit' do
    it 'includes the requirement in each entry' do
      expect(matrix.unit).to eq(
        [
          { requirement: 'openvox', puppet: 8, ruby: '3.2' },
          { requirement: 'openvox', puppet: 7, ruby: '2.7' },
        ],
      )
    end

    context 'without requirements' do
      let(:requirements) { [] }

      it 'returns an empty unit matrix' do
        expect(matrix.unit).to eq([])
      end
    end
  end

  describe '#beaker' do
    it 'reports skipped EOL OS through the warner without writing to stdout' do
      expect { matrix.beaker(Date.new(2030, 1, 1)) }.not_to output.to_stdout
      expect(messages).to include('Skipping EOL operating system CentOS 7')
    end
  end
end
