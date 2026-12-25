# frozen_string_literal: true

module Neuronet
  # Maximum values for biases and weights
  # :reek:Attribute
  module Config
    class << self; attr_accessor :bias_clamp, :weight_clamp; end
    self.bias_clamp   = 18.0
    self.weight_clamp = 9.0

    def self.clamp_bias(bias) = bias.clamp(-bias_clamp, bias_clamp)
    def self.clamp_weight(weight) = weight.clamp(-weight_clamp, weight_clamp)
  end
end
