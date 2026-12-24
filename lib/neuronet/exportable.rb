# frozen_string_literal: true

module Neuronet
  # Exportable serializes network biases and weights only.
  # Human-readable, compact, excludes activations.
  module Exportable
    def export(writer) = Export.new(self, writer).run
    def export_to_file(filename) = File.open(filename, 'w') { export it }
    def import(reader) = Import.new(self, reader).run
    def import_from_file(filename) = File.open(filename, 'r') { import it }
  end

  # Writes a serialized network (biases and weights) to a writer.
  # rubocop:disable-next Style/ClassAndModuleChildren
  class Exportable::Export
    def initialize(network, writer)
      @network = network
      @writer = writer
    end

    def run
      write_header
      @network.each_with_index do |layer, layer_idx|
        write_layer(layer, layer_idx) unless layer_idx.zero?
      end
    end

    private

    def write_header
      sizes = @network.map(&:size)
      @writer.puts "# #{@network.class}"
      # The first "float" here is the number of layers in the FFN...
      # Just to be consistent:
      @writer.puts "#{sizes.size.to_f} #{sizes.join(' ')}"
    end

    def write_layer(layer, layer_idx)
      layer.each_with_index do |neuron, neuron_idx|
        write_neuron(neuron, layer_idx, neuron_idx)
      end
    end

    def write_neuron(neuron, layer_idx, neuron_idx)
      coords = "#{layer_idx} #{neuron_idx}"
      @writer.puts "# neuron = FFN[#{layer_idx}, #{neuron_idx}]"
      @writer.puts "#{neuron.bias} #{coords}"
      neuron.connections.each_with_index do |connection, conn_idx|
        @writer.puts "#{connection.weight} #{coords} #{conn_idx}"
      end
    end
  end

  # Reads and validates a serialized network from a reader.
  # rubocop:disable-next Style/ClassAndModuleChildren
  class Exportable::Import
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

    def read_layer(layer, layer_idx)
      layer.each_with_index do |neuron, neuron_idx|
        read_neuron(neuron, layer_idx, neuron_idx)
      end
    end

    def next_data
      while (line = @reader.gets)
        next if /\A\s*(?:#|\z)/.match?(line)

        value, *indices = line.split
        return [value.to_f, *indices.map(&:to_i)]
      end
    end

    def read_neuron(neuron, layer_idx, neuron_idx)
      prefix = [layer_idx, neuron_idx]
      neuron.bias = read_value('bias', prefix)
      neuron.connections.each_with_index do |connection, conn_idx|
        connection.weight = read_value('weight', [*prefix, conn_idx])
      end
    end

    def read_value(kind, expected)
      value, *indices = next_data
      return value if indices == expected

      raise "bad #{kind} index: #{indices}, expected #{expected}"
    end
  end
end

Neuronet::Exportable.private_constant :Export, :Import
