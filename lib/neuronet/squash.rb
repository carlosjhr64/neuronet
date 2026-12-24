# frozen_string_literal: true

module Neuronet
  # Squash provides logistic sigmoid function.
  # rubocop:disable-next Naming/MethodParameterName
  # :reek:UncommunicativeParameterName
  module Squash
    def self.attenuate(x) = 1.0 / (1.0 + x)
    def self.compress(x)  = x / (1.0 + x)

    # Logistic sigmoid(squash): maps Real to (0, 1).
    def sigmoid(z)
      z >= 0 ? Squash.attenuate(Math.exp(-z)) : Squash.compress(Math.exp(z))
    end
    alias squash sigmoid

    def self.uncompress(x) = x / (1.0 - x)

    # Inverse sigmoid, logit(unsquash): maps (0, 1) to Real.
    def logit(p) = Math.log(Squash.uncompress(p))
    alias unsquash logit

    module_function :squash, :unsquash, :sigmoid, :logit
  end
end
