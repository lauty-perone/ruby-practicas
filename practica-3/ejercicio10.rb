def procesar_archivo(ruta_archivo, &bloque) 
    lineas_procesadas = 0

    begin 
        File.open(ruta_archivo, 'r') do |archivo| 
            archivo.each_line do |linea| 
                begin 
                    resultado = yield linea.strip 
                    puts resultado 
                    lineas_procesadas += 1 
                rescue StandardError => e 
                    puts "Error encontrado: #{e.message} (#{e.class})" 
                end 
            end 
        end 
    
    rescue Errno::ENOENT 
        puts "El archivo '#{ruta_archivo}' no se encontró." 
    rescue IOError => e 
        puts "Error de entrada/salida: #{e.message} (#{e.class})" 
    end

    lineas_procesadas 

end

puts procesar_archivo('./datos.txt') { |linea| Integer(linea) }

