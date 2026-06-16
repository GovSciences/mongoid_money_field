# coding: utf-8

require "money"
require 'monetize'
require 'monetize/core_extensions'

require "mongoid_money_field/type"
require "mongoid_money_field/version"
require "mongoid_money_field/field"

module Mongoid
  module MoneyField
    extend ActiveSupport::Concern

    module ClassMethods
      def money_field(*columns)
        opts = columns.last.is_a?(Hash) ? columns.pop : {}

        [columns].flatten.each do |name|
          # Mongoid 8+ requires field types to be Classes, not instances.
          # Create a unique MoneyType subclass per field so options can be
          # carried as class-level state while satisfying this requirement.
          type_class = Class.new(MoneyType) do
            @money_options = opts

            class << self
              attr_reader :money_options

              def demongoize(object)
                new(money_options).demongoize(object)
              end

              def mongoize(object)
                new(money_options).mongoize(object)
              end

              def evolve(object)
                new(money_options).evolve(object)
              end
            end
          end

          field name, type: type_class, default: opts[:default]
          validates_presence_of name if opts[:required]
        end
      end
    end

  end
end

if Object.const_defined?("SimpleForm")
  require "mongoid_money_field/simple_form/money_input"
end

if Object.const_defined?("RailsAdmin")
  require "mongoid_money_field/rails_admin"
end