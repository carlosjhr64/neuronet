# frozen_string_literal: true

module Neuronet
  # GradientDescent adds standard stochastic gradient descent (Rumelhart-
  # Hinton-Williams backpropagation) to any Arrayable network (Perceptron,
  # MLP, Deep, FeedForward).
  #
  # Unlike `Backpropagate` (uniform scalar broadcast from a single pivot
  # output), this mixin sweeps layers in reverse, accumulates exact
  # chain-rule deltas using unmodified weights, and updates all outputs and
  # hidden layers in one O(|E|) pass.
  module GradientDescent
    # Performs one forward pass and one exact gradient-descent update step.
    def gd_train(inputs, targets, rate: 0.1)
      Step.new(self, rate:).call(inputs, targets)
    end

    # Trains on each `[inputs, targets]` pair using online gradient descent.
    def gd_pairs(pairs, rate: 0.1)
      pairs.each { |inputs, targets| gd_train(inputs, targets, rate:) }
    end

    # :reek:FeatureEnvy
    def self.randomize_neuron(neuron, bound)
      neuron.bias = 0.0
      neuron.connections.each do |connection|
        connection.weight = Config.clamp_weight(rand(-bound..bound))
      end
    end

    def self.randomize_layer(layer, bound)
      layer.each { |neuron| randomize_neuron(neuron, bound) }
    end

    # Initializes weights with Xavier/Glorot uniform random values (scaled
    # by `scale`) and resets biases to 0.0 to break symmetry.
    def randomize!(scale: 1.0)
      to_a.each_cons(2) do |prev, layer|
        bound = scale * Math.sqrt(6.0 / (prev.size + layer.size))
        GradientDescent.randomize_layer(layer, bound)
      end
      self
    end
  end

  # Executes one forward and reverse-layer gradient-descent step on a network.
  # rubocop:disable-next Style/ClassAndModuleChildren
  class GradientDescent::Step
    def initialize(network, rate:)
      @network = network
      @rate    = rate
      @errors  = Hash.new(0.0).compare_by_identity
    end

    def call(inputs, targets)
      actuals = @network * inputs
      layers  = @network.to_a
      update_output_layer(layers[-1], targets, actuals)
      layers[1...-1].reverse_each { |layer| update_hidden_layer(layer) }
    end

    private

    def update_output_layer(layer, targets, actuals)
      layer.each_with_index do |neuron, index|
        apply_delta(neuron, targets[index] - actuals[index])
      end
    end

    def update_hidden_layer(layer)
      layer.each do |neuron|
        activation = neuron.activation
        delta = @errors[neuron] * activation * (1.0 - activation)
        apply_delta(neuron, delta)
      end
    end

    # :reek:FeatureEnvy
    def apply_delta(neuron, delta)
      neuron.connections.each { |conn| update_connection(conn, delta) }
      neuron.bias = Config.clamp_bias(neuron.bias + (@rate * delta))
    end

    # :reek:FeatureEnvy
    def update_connection(connection, delta)
      upstream = connection.neuron
      weight   = connection.weight
      @errors[upstream] += weight * delta
      updated = weight + (@rate * delta * upstream.activation)
      connection.weight = Config.clamp_weight(updated)
    end
  end
end

Neuronet::GradientDescent.private_constant :Step
