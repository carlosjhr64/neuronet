# frozen_string_literal: true

module Neuronet
  # Arrayable avoids explicit `to_a` calls for common Array methods.
  module Arrayable
    def [](index)  = to_a[index]
    def each(&blk) = to_a.each { blk[it] }

    def each_with_index(&blk)
      to_a.each_with_index { |obj, idx| blk[obj, idx] }
    end

    def map(&)     = to_a.map(&)
    def reverse    = to_a.reverse
    def size       = to_a.size
  end
end
