# frozen_string_literal: true

module Neuronet
  # Writes a serialized network (biases and weights) to a writer.
  class Export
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
end
