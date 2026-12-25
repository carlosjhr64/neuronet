# frozen_string_literal: true

module Neuronet
  # Backpropagate provides simple, clamp-limited weight/bias updates.
  module Backpropagate
    def reset_backpropagated!
      return unless @backpropagated

      @backpropagated = false
      connections.each { it.neuron.reset_backpropagated! }
    end

    def backpropagate!(error)
      reset_backpropagated!
      backpropagate(error)
    end

    # Back-propagates errors, updating bias and connection weights.
    # Clamps updates.
    # Recursively calls on connected neurons.
    def backpropagate(error)
      return if @backpropagated

      @backpropagated = true
      update_bias(error)
      update_connections(error)
    end

    private

    def update_bias(error)
      self.bias = Config.clamp_bias(bias + error)
    end

    # :reek:FeatureEnvy
    def update_connections(error)
      connections.each do |connection|
        neuron = connection.neuron
        weight = connection.weight + (neuron.activation * error)
        connection.weight = Config.clamp_weight(weight)
        neuron.backpropagate(error)
      end
    end
  end
end
