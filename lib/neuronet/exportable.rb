# frozen_string_literal: true

module Neuronet
  # Exportable serializes network biases and weights only.
  # Human-readable, compact, excludes activations.
  module Exportable
    def export(writer) = Export.new(self, writer).run
    def export_to_file(filename) = File.open(filename, 'w') { export it }
    def import(reader) = Import.new(self, reader).run
    def import_from_file(filename) = File.open(filename, 'r') { import it }
  end
end
