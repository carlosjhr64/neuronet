# frozen_string_literal: true

module Neuronet
  # Reads and validates a serialized network from a reader.
  class Import
    def initialize(network, reader)
      @network = network
      @reader = reader
    end

    def run
      verify_header
      @network.each_with_index do |layer, layer_idx|
        read_layer(layer, layer_idx) unless layer_idx.zero?
      end
      raise 'Expected end of file.' if next_data
    end

    private

    def verify_header
      size, *sizes = next_data
      raise 'Size/Sizes mismatch' unless size == sizes.size
      raise 'Sizes mismatch' unless sizes == @network.map(&:size)
    end

    def next_data
      while (line = @reader.gets)
        next if /\A\s*(?:#|\z)/.match?(line)

        value, *indices = line.split
        return [value.to_f, *indices.map(&:to_i)]
      end
    end

    def read_layer(layer, layer_idx)
      layer.each_with_index do |neuron, neuron_idx|
        read_neuron(neuron, layer_idx, neuron_idx)
      end
    end

    def read_value(kind, expected)
      value, *indices = next_data
      return value if indices == expected

      raise "bad #{kind} index: #{indices}, expected #{expected}"
    end

    def read_neuron(neuron, layer_idx, neuron_idx)
      prefix = [layer_idx, neuron_idx]
      neuron.bias = read_value('bias', prefix)
      neuron.connections.each_with_index do |connection, conn_idx|
        connection.weight = read_value('weight', [*prefix, conn_idx])
      end
    end
  end
end
