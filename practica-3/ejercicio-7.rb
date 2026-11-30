
# Este script lee una secuencia de no menos de 15 números desde teclado y luego imprime el resultado de la división

# de cada número por su entero inmediato anterior.



# Como primer paso se pide al usuario que indique la cantidad de números que ingresará.

# cantidad = 0

# while cantidad < 15

#   puts 'Cuál es la cantidad de números que ingresará? Debe ser al menos 15'

#   cantidad = Integer(gets)

# end



# # Luego se almacenan los números

# numeros = 1.upto(cantidad).map do

#   puts 'Ingrese un número'

#   numero = Integer(gets)

# end

# resultado = numeros.map { |x| x / (x - 1) }


# Y finalmente se imprime cada número dividido por su número entero inmediato anterior

cantidad \= 0 while cantidad \< 15 
  puts 'Cuál es la cantidad de números que ingresará? Debe ser al menos 15' 
  begin 
    
    cantidad \= Integer(gets) 
    rescue ArgumentError 
      puts 'Entrada inválida. Ingrese un número válido:' 
    retry 
  end 
end

resultado \= numeros.map do |x| begin 
      x / (x \- 1\) 
    rescue ZeroDivisionError 
      puts 'No se puede dividir por cero. Ingrese un número diferente:' 
    retry 
  end 
end

puts 'El resultado es: %s' % resultado.join(', ')



# Luego se almacenan los números

numeros \= 1.upto(cantidad).map do 
  puts 'Ingrese un número' 
  
  begin 
    numero \= Integer(gets) 
  rescue ArgumentError 
    puts 'Entrada inválida. Ingrese un número válido:' 
    retry 
  end 
end

# Y finalmente se imprime cada número dividido por su número entero inmediato anterior


puts 'El resultado es: %s' % resultado.join(', ')