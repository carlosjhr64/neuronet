# frozen_string_literal: true

module Neuronet
  # Noisy Backpropagate
  module NoisyBackpropagate
    include Backpropagate

    private

    def update_bias(error)
      self.bias = Config.clamp_bias(bias + (error * (rand + rand)))
    end

    # :reek:FeatureEnvy
    def update_connections(error)
      connections.each do |connection|
        neuron = connection.neuron
        weight = connection.weight +
                 (neuron.activation * error * Math.sqrt(rand + rand))
        connection.weight = Config.clamp_weight(weight)
        neuron.backpropagate(error)
      end
    end
  end
end
