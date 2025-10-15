Entrega – Pruebas de rendimiento con JMeter - Anthony Figueredo

# LINK AL REPO DE GIT: https://github.com/anthonyfigueredo/ejercicio5

Descripción general
Este proyecto implementa un flujo automatizado de pruebas de rendimiento sobre la API pública "httpbin.org".
Tiene como objetivo ejecutar pruebas de carga controladas, generar reportes HTML y aplicar umbrales automáticos, para así determinar si el sistema cumple con los criterios definidos.

---

Estructura del proyecto

entrega5/
├── config/
│ ├── test.properties # Configuración de variables de prueba (threads, rampup, duración, endpoints)
│ └── Check-Thresholds.ps1 # Script PowerShell de validación automática de umbrales
├── test-plans/
│ └── api-performance.jmx # Plan de prueba JMeter parametrizado
├── results/
│ ├── results.jtl # Resultados crudos de la ejecución
│ └── html-report/ # Dashboard HTML generado por JMeter
├── .github/workflows/
│ └── performance.yml # Pipeline opcional de CI/CD en GitHub Actions
└── README.md # Documento actual


# La forma más rápida de correr las pruebas es mediante Docker Compose.
# Solo hay que ejecutar el siguiente comando desde la raíz del proyecto:

docker compose up --abort-on-container-exit

# SE DEBERÍA OBTENER UNA SALIDA SIMILAR A LA SIGUIENTE: 

P95: 450 ms | Error rate: 0.00% | Throughput: 32.4 RPS
PASS: Todos los umbrales se cumplieron




# EN CASO DE QUERER EJECUTARLO DE MANERA LOCAL SEGUIR LOS SIGUIENTES PASOS:

Ejecución local paso a paso

Ejecutar el plan de pruebas
Ejecuta el JMeter en modo sin interfaz gráfica.

En Powershell =
& "C:\apache-jmeter-5.6.3\bin\jmeter.bat" -n `
  -t "test-plans\api-performance.jmx" `
  -p "config\test.properties" `
  -l "results\results.jtl"

Esto hace que genere los resultados en results\results.jtl.

Generar el reporte HTML
Crea el dashboard visual a partir del archivo .jtl:


& "C:\apache-jmeter-5.6.3\bin\jmeter.bat" `
  -g "results\results.jtl" `
  -o "results\html-report" `
  -Jjmeter.reportgenerator.apdex_satisfied_threshold=500 `
  -Jjmeter.reportgenerator.apdex_tolerated_threshold=1500

Luego, abre el reporte, se puede abrir tanto manual, yendo a la carpeta, o por línea de código en powershell:


start .\results\html-report\index.html

Validar umbrales automáticos (Gate)
Este script lo que hace básicamente es para ver si el test pasó o falló según los criterios que hayamos definido.


powershell -ExecutionPolicy Bypass -File .\config\Check-Thresholds.ps1 -ResultsFile .\results\results.jtl

Ejemplo de salida:

P95: 450 ms | Error rate: 0.00% | Throughput: 32.4 RPS
PASS: Todos los umbrales se cumplieron

En el caso real de la actividad, la salida fue:

P95: 0 ms | Error rate: 97.93% | Throughput: 1893.12 RPS
FAIL: Error rate (97.93%) > 1%


Criterios de umbrales

Los valores actuales que fueron aplicados son:

Métrica			Umbral		Criterio
P95 (latencia)		≤ 500 ms	Si supera, el pipeline falla
Tasa de error		≤ 1 %		Si excede, se marca FAIL
Throughput (RPS)	≥ 30 RPS	Si baja, se marca FAIL


Escenario de prueba:

Usuarios concurrentes: 50
Ramp-up: 120 segundos
Duración total: 10 minutos

Los Endpoints probados:
https://httpbin.org/status/200 (respuesta rápida)
https://httpbin.org/delay/1 (respuesta lenta)

Tipo de prueba realizada: carga sostenida con múltiples endpoints de comportamiento distinto.

# Pequeña observación: 

Al estar usando httpbin.org (el cual es un servicio público), entiendo que es normal que aparezcan errores con cargas altas.

Para una ejecución más liviana y de validación rápida, se podría reducir a threads=20, duration=30 en config/test.properties.