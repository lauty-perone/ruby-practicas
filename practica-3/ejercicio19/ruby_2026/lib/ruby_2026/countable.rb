# lib/ruby_2026/countable.rb
module ClassMethods
  def count_invocations_of(*metodos)
    metodos.each do |sym|
        original_sym = :"__countable_original_#{sym}"

        alias_method original_sym, sym

        define_method(sym) do
            @countable_invocations ||= Hash.new(0)

            @countable_invocations[sym.to_sym] += 1

            send(original_sym)
        end
      end
    end
end

module Ruby2026
    module Countable
        def self.included(base)
            base.extend(ClassMethods)
        end

        def invoked(sym)
            @countable_invocations ||= Hash.new(0)
            @countable_invocations[sym.to_sym]
        end

        def invoked?(sym)
            invoked(sym) > 0
        end
    end
end