---

title: "Práctica 3: Excepciones, gemas y Bundler" subject: "Excepciones, gemas y Bundler" titlepage: true ...

En esta tercera práctica del taller trataremos en mayor profundidad las excepciones como herramienta para el control del flujo de un programa en Ruby, e incorporaremos las librerías reutilizables que el lenguaje provee como elementos de primer nivel del mismo.

# Excepciones

1. Investigá la jerarquía de clases que presenta Ruby para las excepciones. ¿Para qué se utilizan las siguientes clases?

   * `ArgumentError` < StandardError --> Se recibe una cantidad incorrecta de argumentos o un argumento con un valor/formato inválido

   * `IOError` < StandardError --> Falla una operacion de entrada/salida, por ejemplo leer o escribir en un stream o archivo ya cerrado.

   * `NameError` < StandardError -->  Se usa un nombre de variable local, constante o metodo sin () que no esta definidoc (incluye NoMethodError, que herera de NameError)

   * `NotImplementedError` < ScriptError --> Señala que una funcionalidad o metodo abstracto aun no esta implementado(muy comun en metodos base que las subclases deben sobreescribir)

   * `RuntimeError` < StandardError --> Error generico en tiempo de ejecucion. Es la clase por defecto cuando haces raise "un mensaje" sin especificar clase.

   * `StandardError` < Exception --> Base de la mayoria de los errores normales de aplicacion. Si haces rescue sin indicar clase, atrapa StandardError y subclases.

   * `StopIteration` < StandardError --> Indica que un Enumerator llego al final de sus elementos. Los bucles y metodos de Ruby la manejan internamente para detener la iteracion.

   * `SystemExit` < Exception --> Se lanza al llamar a exit o exit(status) para terminar el programa de forma controlada.   

   * `SystemStackError` < Exception --> Se desborda la pila de llamadas (stack overflow), casi siempre por una recursion infinita sin caso base.

  * `TypeError` < StandardError --> Se intenta operar con un objeto de un tipo distinto al esperado.

   * `ZeroDivisionError` < StandardError --> Se intenta dividr un numero entero por cero. En float da Infinity, no lanza error.  


2. ¿Cuál es la diferencia entre `raise` y `throw`? ¿Para qué usarías una u otra opción?

Raise es para errores y excepciones
Throw / catch es para control de flujo.

Usá raise cuando algo salió mal o no se cumple una precondición válida del dominio/programa, y querés interrumpir el camino normal o permitir que una capa superior decida qué hacer con el error:

Validar argumentos inválidos (ArgumentError, o excepciones propias como EsUnStringVacio).

Reportar fallos inesperados (archivos inexistentes, fallos de red, división por cero).

Usá throw y catch cuando no hay ningún error, sino que querés cortar la ejecución de varios niveles anidados (por ejemplo, matrices, búsquedas o recursión) en cuanto encontrás lo que buscabas y devolver un valor directo al catch.


3. ¿Para qué sirven `begin .. rescue .. else` y `ensure`? Pensá al menos 2 casos concretos en que usarías estas sentencias en un script Ruby.

Begin: delimita el bloque donde se ejecuta la operacion principal que puede fallar.

Rescue: captura y maneja excepciones lanzadas dentro de begin (o de else). Si se ejecuta, evita que el programa aborte sin control.

Else: se ejecuta solo si begin termina sin lanzar excepciones. Sirve para correr el paso siguiente o el porcesamiento del resultado sin que sus propios errores queden disfrazados como fallos del begin.

Ensure: se ejecuta siempre al salir del bloque (begin, rescue o else), haya ocurrido un error o no. Se usa para liberar recursos.

Caso 1: Leer y parsear un archivo de configuración
Al abrir un archivo JSON y parsearlo, conviene separar la apertura/lectura, el parseo exitoso y el cierre del archivo:

require 'json'

archivo = nil

begin
  archivo = File.open('config.json', 'r')
  contenido = archivo.read
rescue Errno::ENOENT
  puts 'No se encontró config.json; se usarán valores por defecto.'
  config = { 'reintentos' => 3 }
rescue IOError => e
  puts "Error de lectura en el archivo: #{e.message}"
  config = { 'reintentos' => 3 }
else
  # Solo se ejecuta si leer el archivo no lanzó excepciones.
  # Un JSON mal formado lanzará JSON::ParserError fuera del rescue anterior.
  config = JSON.parse(contenido)
  puts 'Configuración cargada correctamente.'
ensure
  # Se ejecuta siempre para no dejar el descriptor de archivo abierto.
  archivo.close if archivo && !archivo.closed?
end

Caso 2: Procesar un lote de registros y registrar el fin del intento
En un script que valida y procesa datos de entrada, else confirma el procesamiento cuando no hubo error de validación y ensure registra siempre que terminó el intento:

def procesar_edad(entrada)
  edad = Integer(entrada)
  raise ArgumentError, 'La edad debe ser mayor o igual a 0' if edad < 0
rescue ArgumentError => e
  puts "Entrada inválida (#{entrada.inspect}): #{e.message}"
else
  puts "Edad válida registrada: #{edad} años."
ensure
  puts 'Fin de la validación del registro.'
end

procesar_edad('28')
procesar_edad('-5')
procesar_edad('abc')

4. ¿Para qué sirve `retry`? ¿Cómo podés evitar caer en un loop infinito al usarla?

Retry se usa dentro de una clausula rescue para volver a ejecutar el bloque begin desde el principio. Sirve para operaciones transitorias o recuperables donde un reintento puede funcionar.

Si usás retry sin freno y la condición que provoca el error nunca cambia, el programa se queda reintentando para siempre. Para evitarlo, se usan contadores de intentos o límites de tiempo / reintentos:

1 - Contador de intentos con límite máximo (max_intentos): incrementás un contador antes de hacer retry y dejás de reintentar (o relanzás la excepción con raise) al alcanzar el tope.

2 - Pausa progresiva (backoff): agregás un sleep entre intentos para dar tiempo a que se libere el recurso externo.

3 - Condición de corte explícita: solo hacés retry si el error es recuperable y aún quedan reintentos disponibles.


5. ¿Para qué sirve `redo`? ¿Qué diferencias principales tiene con `retry`?

redo sirve para repetir la iteracion actual de un bucle o bloque desde su primera linea, sin volver a evaluar la condicion del bucle ni avanzar al siguiente elemento.

Cuando se ejecuta redo dentro de un blucle o dentro de un bloque iterador, el control salta directo al comienzo de esa misma iteracion.

Diferencias principales entre redo y retry

Dónde se usa 

redo: Dentro de un bucle o iteración de bloque (each, times, while, loop, etc.)
retry: Dentro de una cláusula rescue (manejo de excepciones).

Qué repite

redo : La iteración actual del bucle o bloque, desde su inicio.
retry : Todo el bloque begin ... end (o método/bloque protegido) desde su primera línea.

Relación con errores

redo : Es control de flujo en bucles (puede usarse con o sin rescue).
retry : Está pensado para reintentar tras capturar una excepción en rescue.

Condición o elemento

redo : No avanza al siguiente elemento ni reevalúa la cabecera del bucle
retry : Reinicia desde el comienzo del begin y vuelve a ejecutar toda la lógica protegida.

Con redo (repite el mismo paso dentro de una iteración):

``` ruby
["a", "b", "c"].each do |letra|
  print "Procesando #{letra}: "
  if letra == "b" && !defined?(@repetido)
    @repetido = true
    puts "reintentando '#{letra}'"
    redo
  end
  puts "listo"
end
```

Con retry (reintenta un begin completo al fallar):
``` ruby
intentos = 0
begin
  intentos += 1
  raise "Error temporal" if intentos < 2
  puts "Éxito en intento #{intentos}"
rescue RuntimeError
  retry
end
```

Regla práctica

Usá redo cuando querés volver a correr la iteración en curso de un bucle o bloque sin pasar al siguiente paso.

Usá retry dentro de un rescue cuando querés volver a ejecutar desde el inicio del begin tras un error recuperable.

6. Analizá y probá los siguientes métodos, que presentan una lógica similar, pero ubican el manejo de excepciones en distintas partes del código. ¿Qué resultado se obtiene en cada caso? ¿Por qué?

   ```ruby

   def opcion_1

     a = [1, nil, 3, nil, 5, nil, 7, nil, 9, nil]

     b = 3

     c = a.map do |x|

       x * b

     end

     puts c.inspect

   rescue

     0

   end

   Devuelve 0 pero no lo esta imprimiendo. Captura la excepcion con rescue al multiplicar nil por un valor. 

   def opcion_2

     c = begin

           a = [1, nil, 3, nil, 5, nil, 7, nil, 9, nil]

           b = 3

           a.map do |x|

             x * b

           end

         rescue

           0

         end

     puts c.inspect

   end

   Imprime 0 , en este caso se captura la excepcion manejandolo con rescue.



   def opcion_3

     a = [1, nil, 3, nil, 5, nil, 7, nil, 9, nil]

     b = 3

     c = a.map { |x| x * b } rescue 0

     puts c.inspect

   end

    Lo mismo que el anterior pero se maneja la excepcion porque el fallo y el manejo estna incluidas en la misma instrucción.
   

   def opcion_4

     a = [1, nil, 3, nil, 5, nil, 7, nil, 9, nil]

     b = 3

     c = a.map { |x| x * b rescue 0 }

     puts c.inspect

   end
  
    Imprime el arreglo entero correctamente reemplazando los valores nil por cero, ya que se maneja la excepcion de la misma manera que el anterior.
   ```

7. Suponé que tenés el siguiente script y se te pide que lo hagas *resiliente* (tolerante a fallos), intentando siempre que se pueda recuperar la situación y volver a intentar la operación que falló. Realizá las modificaciones que consideres necesarias para lograr que este script sea más robusto.

   ```ruby

   # Este script lee una secuencia de no menos de 15 números desde teclado y luego imprime el resultado de la división

   # de cada número por su entero inmediato anterior.

   

   # Como primer paso se pide al usuario que indique la cantidad de números que ingresará.

   cantidad = 0

   while cantidad < 15

     puts 'Cuál es la cantidad de números que ingresará? Debe ser al menos 15'

     cantidad = Integer(gets)

   end

   

   # Luego se almacenan los números

   numeros = 1.upto(cantidad).map do

     puts 'Ingrese un número'

     numero = Integer(gets)

   end

   

   # Y finalmente se imprime cada número dividido por su número entero inmediato anterior

   resultado = numeros.map { |x| x / (x - 1) }

   puts 'El resultado es: %s' % resultado.join(', ')

   ```

cantidad \= 0 while cantidad \< 15 puts 'Cuál es la cantidad de números que ingresará? Debe ser al menos 15' begin cantidad \= Integer(gets) rescue ArgumentError puts 'Entrada inválida. Ingrese un número válido:' retry end end

# Luego se almacenan los números

numeros \= 1.upto(cantidad).map do puts 'Ingrese un número' begin numero \= Integer(gets) rescue ArgumentError puts 'Entrada inválida. Ingrese un número válido:' retry end end

# Y finalmente se imprime cada número dividido por su número entero inmediato anterior

resultado \= numeros.map do |x| begin x / (x \- 1\) rescue ZeroDivisionError puts 'No se puede dividir por cero. Ingrese un número diferente:' retry end end

puts 'El resultado es: %s' % resultado.join(', ')

# Resolución

```ruby

cantidad = 0 

while cantidad < 15 
  puts 'Cuál es la cantidad de números que ingresará? Debe ser al menos 15' 
  begin 
    
    cantidad = Integer(gets) 
    rescue ArgumentError 
      puts 'Entrada inválida. Ingrese un número válido:' 
    retry 
  end 
end

# Luego se almacenan los números

numeros = 1.upto(cantidad).map do 
  puts 'Ingrese un número' 
  
  begin 
    numero = Integer(gets) 
  rescue ArgumentError 
    puts 'Entrada inválida. Ingrese un número válido:' 
    retry 
  end 
end

resultado = numeros.map do |x| begin 
      x / (x \- 1\) 
    rescue ZeroDivisionError 
      puts 'No se puede dividir por cero. Ingrese un número diferente:' 
    retry 
  end 
end

puts 'El resultado es: %s' % resultado.join(', ')

# Y finalmente se imprime cada número dividido por su número entero inmediato anterior


puts 'El resultado es: %s' % resultado.join(', ')

```

8. Partiendo del script que modificaste en el inciso anterior, implementá una nueva clase de excepción que se utilice para indicar que la entrada del usuario no es un valor numérico entero válido. ¿De qué clase de la jerarquía de `Exception` heredaría?

```ruby
  class NotNumber < ArgumentError; end

def leer_entero(mensaje)
  loop do
    puts mensaje
    begin
      return Integer(gets)
    rescue ArgumentError
      raise NotNumber, 'La entrada no es un número entero válido'
    end
  rescue NotNumber => e
    puts "#{e.message}. Intentá nuevamente:"
  end
end

cantidad = 0
while cantidad < 15
  cantidad = leer_entero('¿Cuál es la cantidad de números que ingresará? Debe ser al menos 15')
end

numeros = 1.upto(cantidad).map do |i|
  leer_entero("Ingrese el número #{i} de #{cantidad}:")
end

resultado = numeros.map do |x|
  while x == 1
    puts 'No se puede dividir por cero (x - 1 sería 0). Ingrese otro número:'
    x = leer_entero('Nuevo número:')
  end
  x / (x - 1)
end

puts 'El resultado es: %s' % resultado.join(', ')
```

9. Dado el siguiente código:

   ```ruby

   def fun3

     puts "Entrando a fun3"

     raise RuntimeError, "Excepción intencional"

     puts "Terminando fun3"

   rescue NoMethodError => e

     puts "Tratando excepción por falta de método"

   rescue RuntimeError => e

     puts "Tratando excepción provocada en tiempo de ejecución"

   rescue

     puts "Tratando una excepción cualquiera"

   ensure

     puts "Ejecutando ensure de fun3"

   end

   

   def fun2(x)

     puts "Entrando a fun2"

     fun3

     a = 5 / x

     puts "Terminando fun2"

   end

   

   def fun1(x)

     puts "Entrando a fun1"

     fun2 x

   rescue

     puts "Manejador de excepciones de fun1"

     raise

   ensure

     puts "Ejecutando ensure de fun1"

   end

   

   begin

     x = 0

     begin

       fun1 x

     rescue Exception => e

       puts "Manejador de excepciones de Main"

       if x == 0

         puts "Corrección de x"

         x = 1

         retry

       end

     end

     puts "Salida"

   end

   ```

   1. Seguí el flujo de ejecución registrando la traza de impresiones que deja el programa, analizando por qué partes del código va pasando y justificando esos pasos.  

Entrando a fun1 --> Primer puts de fun1.

Entrando a fun2 --> Primer puts de fun2 llamado por fun1   

Entrando a fun3 --> primer puts de fun3 llamado por fun2.
Tratando excepción provocada en tiempo de ejecución --> se ejecuta intencionalmente en fun3.

Ejecutando ensure de fun3 --> se ejecuta el ensure de fun3.

Manejador de excepciones de fun1 --> vuelve al arbol de llamadas porque se detecto una excepcion. Ejecutando este mensaje.

Ejecutando ensure de fun1 --> sigue aca porque se ejecuto el manejador de fun1.

Manejador de excepciones de Main --> programa princiapl.-
Corrección de x --> puts de linea 78.
Entrando a fun1 --> vuelve a ejecutarse todo el bloque del PP por la instruccion retry con X = 1

Entrando a fun2

Entrando a fun3
Tratando excepción provocada en tiempo de ejecución
Ejecutando ensure de fun3

Terminando fun2

Ejecutando ensure de fun1

Salida
   2. ¿Qué pasaría si se permuta, dentro de `fun3`, el manejador de excepciones para `RuntimeError` y el manejador de excepciones genérico (el que tiene el `rescue` vacío)?
   
   Se ejecutaria el vacio.

   3. ¿El uso de `retry` afectaría el funcionamiento del programa si se mueve la línea `x = 0` dentro del segundo `begin` (inmediatamente antes de llamar a `fun1` con `x`)?  

   Se volveria un bucle.
   
10. Implementá un método que reciba dos parámetros: un `String` que representa la ruta a un archivo y un bloque. El método deberá abrir el archivo indicado, leer su contenido y procesar cada linea del mismo con el bloque recibido, imprimiendo a la salida estándar el resultado de cada invocación al bloque.

# Ejemplo de uso:

procesar\_archivo('archivo.txt') do |linea| "Línea procesada: \#{linea}" end

````
Considerá qué posibles excepciones pueden ocurrir, intentá manejarlas, y en caso que
la ejecución del bloque falle para alguna de las líneas, en el lugar que iría la salida
de la ejecución fallida deberá imprimirse
`Error encontrado: mensaje de error (ClaseDelError)`. Finalmente, el
método deberá retornar la cantidad de líneas procesadas correctamente.

Por ejemplo, suponiendo un archivo `/tmp/datos.txt` que tiene el siguiente contenido:

```
2
ruby
5
7
perro
13

vaca
```

Y suponiendo la siguiente ejecución del método:

```ruby
procesar_archivo('/tmp/datos.txt') { |linea| Integer(linea) }
```

Su salida esperada sería:

```
2
Error encontrado: invalid value for Integer(): "ruby" (ArgumentError)
5
7
Error encontrado: invalid value for Integer(): "perro" (ArgumentError)
13
Error encontrado: invalid value for Integer(): "" (ArgumentError)
Error encontrado: invalid value for Integer(): "vaca" (ArgumentError)
```

Y su valor de retorno esperado sería `4`.
````

&nbsp;

def procesar\_archivo(ruta\_archivo, \&bloque) lineas\_procesadas \= 0

begin File.open(ruta\_archivo, 'r') do |archivo| archivo.each\_line do |linea| begin resultado \= yield linea.strip puts resultado lineas\_procesadas \+= 1 rescue StandardError \=\> e puts "Error encontrado: \#{e.message} (\#{e.class})" end end end rescue Errno::ENOENT puts "El archivo '\#{ruta\_archivo}' no se encontró." rescue IOError \=\> e puts "Error de entrada/salida: \#{e.message} (\#{e.class})" end

lineas\_procesadas end

# Ejemplo de uso:

procesar\_archivo('/tmp/datos.txt') { |linea| Integer(linea) }

# Librerías reutilizables en Ruby (Gemas) y Bundler

11. ¿Qué es una *gema*? ¿Para qué sirve? ¿Qué estructura general suele tener?

Una gema es un paquete o librería de software autocontenido que se puede distribuir e instalar fácilmente mediante RubyGems.

¿Para qué sirve?

#### Reutilizar código: 
Evita reescribir soluciones comunes (autenticación, envío de correos, consultas a bases de datos, parsers, clientes HTTP).

#### Extender aplicaciones y herramientas: 
Permite añadir funcionalidades a scripts, aplicaciones web (como Ruby on Rails o Sinatra) o herramientas de línea de comandos (CLI).

#### Gestionar versiones y dependencias: 
Declara qué versión tiene la gema y de qué otras gemas depende, facilitando actualizaciones y entornos reproducibles (especialmente junto a Bundler).

#### Distribuir ejecutables: 
Muchas gemas incluyen comandos de terminal listos para usarse tras instalarse.

### Estructura general de una gema
Aunque una gema mínima puede tener muy pocos archivos, la convención estándar (generada, por ejemplo, con bundle gem nombre_gema) sigue este esquema:

# Estructura general de una gema en Ruby

```text
nombre_gema/
├── Gemfile                 # Dependencias para desarrollo y pruebas
├── Rakefile                # Tareas automatizadas (tests, empaquetado, linters)
├── README.md               # Documentación e instrucciones de uso
├── LICENSE.txt             # Licencia de software (por ejemplo, MIT)
├── nombre_gema.gemspec     # Metadatos, versión, autor, archivos y dependencias
├── lib/
│   ├── nombre_gema.rb      # Punto de entrada principal al hacer `require "nombre_gema"`
│   └── nombre_gema/
│       └── version.rb      # Constante con la versión de la gema (VERSION)
├── exe/                    # Ejecutables opcionales de línea de comandos (o bin/)
└── spec/ o test/           # Pruebas automatizadas (RSpec o Minitest)
```

## Descripción de archivos y carpetas

* **`Gemfile`**: Dependencias para desarrollo y pruebas.
* **`Rakefile`**: Tareas automatizadas (tests, empaquetado, linters).
* **`README.md`**: Documentación e instrucciones de uso.
* **`LICENSE.txt`**: Licencia de software (por ejemplo, MIT).
* **`nombre_gema.gemspec`**: Metadatos, versión, autor, archivos y dependencias.
* **`lib/`**: Código fuente principal de la gema.
  * **`nombre_gema.rb`**: Punto de entrada principal al hacer `require "nombre_gema"`.
  * **`nombre_gema/version.rb`**: Constante con la versión de la gema (`VERSION`).
* **`exe/`**: Ejecutables opcionales de línea de comandos (o `bin/`).
* **`spec/` o `test/`**: Pruebas automatizadas (RSpec o Minitest).


12. ¿Cuáles son las principales diferencias entre el comando `gem` y Bundler? ¿Hacen lo mismo?
``` text
gem = gestor de paquetes individual.
Bundler = gestor de dependencias de un proyecto completo.

¿Qué es gem?

gem es la herramienta que viene con RubyGems, el sistema oficial de distribución de bibliotecas de Ruby.

Con gem instalas, eliminas o consultas gemas en tu sistema.

Qué es Bundler?

Bundler está pensado para administrar las dependencias de un proyecto específico.

En lugar de instalar gemas una por una, declaras qué necesita tu proyecto en un archivo llamado Gemfile.

```
13. ¿Dónde almacenan las gemas que se instalan con el comando `gem`? ¿Y aquellas instaladas con el comando `bundle`?

    > Tip: `gem which` y `bundle show`.

```
gem install: instala en el directorio de gemas activo de Ruby (gem env home), ya sea a nivel de usuario, sistema o versión gestionada (rbenv, rvm, asdf, mise).

bundle install: instala en el GEM_HOME activo o en la ruta configurada para Bundler (como vendor/bundle), asegurando exactamente las versiones del Gemfile.lock.

```    

14. ¿Para qué sirve el comando `gem server`? ¿Qué información podés obtener al usarlo?

```    
gem server inicia un servidor web local (por defecto en http://localhost:8808) para explorar en el navegador las gemas instaladas en tu máquina.

Con él podés consultar:

Listado de gemas instaladas y sus versiones disponibles.

Documentación local (RDoc / RI) de las gemas que la tengan generada.

Detalles básicos de cada gema, como resumen/descripción, dependencias y accesos a su documentación.

```    
15. Investigá un poco sobre *Semantic Versioning* (o *SemVer*). ¿Qué finalidad tiene? ¿Cómo se compone una versión? ¿Ante qué situaciones debería cambiarse cada una de sus partes?

```
Semantic Versioning (SemVer) es un estándar para nombrar versiones de software que comunica el impacto de los cambios y evita conflictos de dependencias (dependency hell).

Composición
Formato base: MAYOR.MENOR.PARCHE (MAJOR.MINOR.PATCH), ej. 2.4.1. Opcionalmente admite pre-lanzamiento (-alpha.1, -rc.1) y metadatos de compilación (+20261201).

Cuándo cambiar cada parte
MAYOR (X.0.0): Cambios incompatibles con versiones anteriores (breaking changes). Resetea MENOR y PARCHE a 0.

MENOR (0.X.0): Funcionalidades nuevas retrocompatibles o marcas de deprecated sin romper compatibilidad. Resetea PARCHE a 0.

PARCHE (0.0.X): Corrección de errores (bug fixes) retrocompatibles o mejoras internas sin cambios en la API pública.

(Las versiones 0.y.z indican desarrollo inicial sin estabilidad garantizada.)

```    

16. Creá un proyecto para probar el uso de Bundler:

    1. Inicializá un proyecto nuevo en un directorio vacío con el comando `bundle init`.

    2. Modificá el archivo `Gemfile` que generaste con el comando anterior y agregá ahí la gema `colorputs`.

    3. Creá el archivo `prueba.rb` y agregale el siguiente contenido:

       ```ruby

       require 'colorputs'

       

       puts "Hola!", :rainbow_bl

       ```

    4. Ejecutá el archivo anterior de las siguientes maneras:

       - `ruby prueba.rb`  
       - `bundle exec ruby prueba.rb`  
    5. Ahora utilizá el comando `bundle install` para instalar las dependencias del proyecto.

    6. Volvé a ejecutar el archivo de las dos maneras enunciadas en el paso **4**.

    7. Creá un nuevo archivo `prueba_dos.rb` con el siguiente contenido:

       ```ruby

       Bundler.require

       

       puts "Chau!", :red

       ```

    8. Ahora ejecutá este nuevo archivo:

       - `ruby prueba_dos.rb`  
       - `bundle exec ruby prueba_dos.rb`  
17. Utilizando el proyecto creado en el punto anterior como referencia, contestá las siguientes preguntas:

    1. ¿Qué finalidad tiene el archivo `Gemfile`?

    El archivo Gemfile es un componente fundamental en proyectos de Ruby que utilizan Bundler, una herramienta de gestión de dependencias. La finalidad principal del archivo Gemfile es definir y especificar las dependencias (gemas) que un proyecto de Ruby necesita para funcionar correctamente. Esto incluye las bibliotecas y extensiones de terceros que se utilizan en el proyecto.

    2. ¿Para qué sirve la directiva `source` del `Gemfile`? ¿Cuántas veces puede estar en un mismo archivo? Muchas veces si se quiere, identifica donde buscar las gemas.

    La directiva source en el Gemfile indica dónde (en qué servidor o repositorio de gemas) debe buscar Bundler para descargar o resolver las gemas.   Puede aparecer varias veces en un mismo Gemfile: se suele poner una fuente general (como source '[https://rubygems.org](https://rubygems.org)') y, si hace falta, definir fuentes adicionales de forma individual por gema (source:) o mediante bloques source '...' do ... end para un grupo de gemas. 

    3. Acorde a cómo agregaste la gema `colorputs`, ¿qué versión se instaló de la misma? Si mañana se publicara la versión `7.3.2`, ¿esta se instalaría en tu proyecto? ¿Por qué? ¿Cómo podrías limitar esto y hacer que sólo se instalen *releases* de la gema en las que no cambie la *versión mayor* de la misma con respecto a la que tenés instalada ahora?

    Qué versión se instaló: Al declarar solo gem 'colorputs' sin restricción de versión, Bundler instala la última versión estable disponible en ese momento (la cual queda fijada en el Gemfile.lock).

    ¿Se instalaría la 7.3.2 si sale mañana?:

    No automáticamente al ejecutar bundle install (porque Gemfile.lock mantiene la versión que ya instalaste).

    Sí, si ejecutás bundle update colorputs (o bundle update), porque en el Gemfile no pusiste ningún límite de versión.

    Cómo limitar para que no cambie la versión mayor: Usando el operador pesimista (~>) indicando solo MAYOR.MENOR de tu versión actual. Por ejemplo, si tenés instalada la 1.2.0 (o 0.2.0):
    ``` ruby    
    gem 'colorputs', '~> 1.2' # permite >= 1.2 y < 2.0 (no sube la versión mayor) 

    ```    

    4. ¿Qué ocurrió la primera vez que ejecutaste `prueba.rb`? ¿Por qué?

    Dio error porque no estaba instalada la gema.

    5. ¿Qué cambió al ejecutar `bundle install`?

    Se instalaron las gemas definidas en Gemfile.

    6. ¿Qué diferencia hay entre `bundle install` y `bundle update`?

bundle install se utiliza para instalar gemas según las versiones registradas en el Gemfile.lock, mientras que bundle update se utiliza para actualizar las gemas a las versiones más recientes que cumplan con las restricciones especificadas en el Gemfile.

```
18. ¿Qué ocurrió al ejecutar `prueba_dos.rb` de las distintas formas enunciadas? ¿Por qué? ¿Cómo modificarías el archivo `prueba_dos.rb` para que funcione correctamente sin importar de cuál de las dos maneras indicadas es ejecutado?

De la primer forma dio error. De la segunda anduvo. 

Al ejecutar ruby archivo.rb a secas, Ruby no carga automáticamente la gema Bundler ni prepara el entorno de dependencias del proyecto, por lo que Bundler.require falla (además de que en tu ejemplo falta require 'bundler' antes de Bundler.require).

¿Por qué ocurre la diferencia?
Con ruby archivo.rb: Ruby arranca sin configurar el load path ni las versiones exactas fijadas en Gemfile y Gemfile.lock (y sin haber hecho require 'bundler'), por lo que no encuentra la constante Bundler ni las gemas instaladas vía Bundler como colorputs.

Con bundle exec ruby archivo.rb: Bundler configura el entorno de Ruby según el Gemfile y Gemfile.lock del proyecto y ejecuta el script dentro de ese contexto.

Agregue require

19. Desarrollá una gema que empaquete toda la funcionalidad implementada en el módulo `Countable` que desarrollaste en la práctica anterior. Llamala con algún nombre distintivo y único. Por ejemplo, podrías llamarla `ruby_2026`.  
    La forma de usarla sería algo similar a esto:  
    ```ruby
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
    ```  
    > Tip: investigá el uso del comando `bundle gem`. \---\> comando propio de Bundler, sirve para crear la estructura basica de una gema. El codigo va dentro de /lib  
20. Si te animás, versioná tu gema en un repositorio Git público y publicala en RubyGems, el hosting público de gemas gratuito por excelencia de Ruby. Luego de hacerlo, agregá la gema como una dependencia en el `Gemfile` del proyecto de prueba de Bundler que hiciste en esta misma práctica, y utilizá tu gema para contar las invocaciones del método que quieras.

    1. ¿Qué pasos tuviste que realizar para publicar la gema?  
    2. ¿Cómo podés cambiar la versión de tu gema y publicarla?  
    3. ¿Cómo incluiste tu gema en el proyecto de prueba?

    > ¡No dejes de enviar un mensaje al foro compartiendo el link a la gema y tu experiencia\!

## Referencias

A la hora de aprender un nuevo lenguaje, una herramienta o un *framework*, es fundamental que te familiarices con sus APIs. Ya sea para conocer clases base del lenguaje o parte de la herramienta que estés comenzado a utilizar, las APIs que te provea serán la forma de sacarle provecho.

Por eso, te dejamos en esta sección algunos links para que puedas consultar la documentación de las herramientas que tratamos en esta práctica:

* RubyGems \- [https\://rubygems.org](https://rubygems.org)  
  * [Guías](https://guides.rubygems.org/)  
* Bundler \- [https\://bundler.io](https://bundler.io)  
  * [Motivación y breve ejemplo](https://bundler.io/rationale.html)  
  * [Gemfile](https://bundler.io/gemfile.html)
