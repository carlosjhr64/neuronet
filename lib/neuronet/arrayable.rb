# frozen_string_literal: true

module Neuronet
  # Arrayable avoids explicit `to_a` calls for common Array methods.
  module Arrayable
    def [](index)  = to_a[index]
    def map(&)     = to_a.map(&)
    def size       = to_a.size
    def each(&blk) = to_a.each { blk[it] }
    def reverse    = to_a.reverse

    def each_with_index(&blk)
      to_a.each_with_index { |obj, idx| blk[obj, idx] }
    end
  end
end
