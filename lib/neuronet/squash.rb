# frozen_string_literal: true

module Neuronet
  # Squash provides logistic sigmoid function.
  # rubocop: disable-next Naming/MethodParameterName
  # :reek:UncommunicativeParameterName
  module Squash
    # Logistic sigmoid(squash): maps Real to (0, 1).
    # category: sigmoid
    def sigmoid(z) = z >= 0 ? attenuate(Math.exp(-z)) : compress(Math.exp(z))
    alias squash sigmoid

    # Inverse sigmoid, logit(unsquash): maps (0, 1) to Real.
    # category: logit
    def logit(p) = Math.log(uncompress(p))
    alias unsquash logit

    # category: auxiliaries
    def attenuate(x)  = 1.0 / (1.0 + x)
    def compress(x)   = x / (1.0 + x)
    def uncompress(x) = x / (1.0 - x)

    module_function :squash, :unsquash,
                    :sigmoid, :logit,
                    :compress, :uncompress, :attenuate
  end
end
