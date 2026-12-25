# frozen_string_literal: true

module Neuronet
  # Backpropagate provides simple, clamp-limited weight and bias updates
  # using uniform scalar error broadcast.
  #
  # Unlike standard gradient-descent backpropagation (Rumelhart-Hinton-
  # Williams) or adaptive optimizers (momentum, RPROP, Adam), this mixin:
  # - Broadcasts the same pre-scaled scalar `error` (typically `error / nju`)
  #   to every reachable upstream neuron instead of propagating chain-rule
  #   deltas (`w * a * (1 - a) * delta`).
  # - Uses sensitivity scaling (`nju` / `expected_nju`) in place of a
  #   hand-tuned learning rate.
  # - Updates each neuron at most once per pass via `@backpropagated`.
  # - Hard-clamps biases and weights via `Config` instead of using weight
  #   decay or gradient clipping.
  # - Relies on `NoisyBackpropagate` (multiplicative noise) or `LayerPresets`
  #   to break symmetry rather than random initial weights.
  module Backpropagate
    # Clears the `@backpropagated` visit flag on this neuron and recursively
    # on any connected upstream neurons that were visited in the last pass.
    def reset_backpropagated!
      return unless @backpropagated

      @backpropagated = false
      connections.each { it.neuron.reset_backpropagated! }
    end

    # Runs a full backpropagation pass from this neuron by clearing prior
    # `@backpropagated` flags and then propagating `error` upstream.
    def backpropagate!(error)
      reset_backpropagated!
      backpropagate(error)
    end

    # Applies one uniform update step if not yet visited in this pass:
    # marks `@backpropagated`, updates `bias` (`bias + error`, clamped) and
    # each incoming connection's `weight` (`weight + activation * error`,
    # clamped), and forwards the same scalar `error` to upstream neurons.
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
