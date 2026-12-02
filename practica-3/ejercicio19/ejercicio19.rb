# ruby nombre funciona la gema ruby_2026 si esta instalada y configurada globalmente.

# require 'bundler'
# Bundler.require # o require 'ruby_2026'

# bundle exec ruby ejercicio19.rb ya que bundle ya configura el entorno y carga el path
require 'ruby_2026'
class MiClase
  include Ruby2026::Countable

  def hola
    puts "Hola"
  end

  def chau
    puts "Chau"
  end

  count_invocations_of :hola, :chau
end

obj = MiClase.new
obj.hola
obj.chau