Como actividad de team building, la empresa  está  pensando  en  organizar  una  competición  sobre **Star Wars** para que sus trabajadores  compitan  en  pequeños  equipos y ver  cuál de ellos  tiene  más  conocimientos  sobre  los  personajes de la franquicia. 

El equipo de Mobile ha decidido  implementar  una  aplicación que **liste  los  personajes** que aparecen  en las películas y de esta  manera  conocer  mejor  qué  personajes  han  coincidido y en  qué  películas de la saga. 

## Requerimientos 
- Cargar  todos  los  personajes y listarlos con paginación de tipo "endless" (Es posible que se deba  realizar  más de una  llamada a la API). *La paginación se debe  implementar sin usar ninguna  librería externa.* En el listado, cómo mínimo, tiene que mostrar:      
    - Foto para identificar el tipo de género     
    - Nombre     
    - Fecha de nacimiento
- Al clicar  en  cualquier  personaje  debe  abrirse  una  nueva  pantalla  en la que se listarán las películas  en que ha participado, ordenado por **fecha de estreno**. Cómo mínimo se tiene que mostrar:     
    - Nombre de la película     
    - Director     
    - Fecha de estreno 
- La app debe  funcionar **sin conexión  a internet** con los  últimos  datos  cargados para que los  miembros del equipo  puedan acceder a la información  en  cualquier  circunstancia.      


## SWAPI (The Star Wars API) 

Fuente: [https://swapi.dev/](https://swapi.dev/) 
Documentación: [https://swapi.dev/documentation](https://swapi.dev/documentation) 

## Extra - No obligatorio 

### Requerimientos 
    
- Añadir un elemento de búsqueda por texto en el listado principal, para poder filtrar el nombre, que permitiría encontrar cualquier personaje de manera  rápida y sencilla. 

 ✅ hecho, la pantalla se abre en un modal, como ya hago algun .push, he querido presentarlo de manera distinta 
 
- Añadir  ordenación por fecha de nacimiento en la pantalla principal. 

 ✅ hecho, el botón hace de toggle, o bien ordena por nacimiento o por ID, me parecia más interesante la ordnacion asi (id) porque cuando paginas, al menos se cargan en orden, de la otra manera en la el fetch pagina 3 podrias cargar alguien que vaya a ser visualizado arriba, y no lo veras hasta que no subas el scroll, auque si que refresca los datos
 
- El equipo  quiere  minimizar al máximo las llamadas a la API. 

 ✅ Creo haber minimazado las llamadas bastante:
 
    En el listado general (**MainVC**), se cargan las de local, teniendo en cuenta que guarde la ultima pagina, para que al llegar al final, busque solo esa ultima pagina, ya que podria ser que se haya añadido algun personaje o que incluso si antes no habia NEXT ahora si lo haya. Es decir si cierras y vuelves a entrar, se listaran los de local, y al llegar abajo pedira la ultima pagina de nuevo (gesionando el NEXT si es que lo hay)
    
    En el buscador (**SearchVC**) carga los resultados de local conforme vas escribiendo en el filtro, pero hay un botón para explicitamente solicitar al servidor esos datos, se usara paginación e irán aparaciendo los **People** en la lista (pq ya se han guardado en local) y si hay paginación al final hay un ProgressView que cargara la siguiente pagina.
    
    En la ficha de People (**DetailPeopleVC**), los Films se descargan sólo 1 vez, si en el proceso de descarga se pierde la conexion, habra un botón para descargar sólo los restantes

    
    

### Cuestionario (a contestar por escrito en el README) 
Contestad las siguientes preguntas  una  vez **terminado  el  proyecto** en el ***README***.
- El equipo Mobile ha ganado  el  concurso y cree que la app puede ser útil para muchos fans de la franquicia, por lo que han  decidido  publicarla  en las tiendas de aplicaciones y monetizarla. Se ha optado  por  mostrar  anuncios  en la aplicación, concretamente  en  los  listados de los  personajes. Los anuncios son generados  por  un SDK  interno de la compañía al que habrá que llamar  cada  vez que necesitemos  generar un anuncio. Cada X personajes  en  los  listados se quiere  mostrar un anuncio. ¿Qué  cambios  realizarías  en  el  proyecto para cubrir  esta  necesidad? 

ℹ️ Sin tener mucho contexto de lo que espera exactamente se me ocurre:
    * Necesitamos el IDFA para usar los anuncios e identificar el disposito como unico, es decir que aunque desintale y vuelva a instalar el device siga teniendo el mismo id.
    
    * Tendriamos que añadir en el info.plist la key **NSUserTrackingUsageDescription** y solicitar permiso para obtener el IDFA seguramente usando **ASIdentifierManager.shared** a no ser que el SDK de la empresa haga algo parecido o más especifico para la compañía, aunque seguramente por detrás use el framework nativo **AdSupport**
    
    * Si queremos distintos anuncios para según que People en la pantalla del (**DetailPeopleVC**), se deberia usar el SDK enviando el (person.id) o similar para obtener el anuncio luego..
    
    * Tendriamos que CREAR una vista en la parte superior o inferior o donde #DesignTeam crea conveniente en la que haremos un .addSubiew del anuncio en la vista auxiliar_container. A no ser que el SDK ya devuelva la vista con lo que solo habrá que colocarla
    
    * Implementar los delegates necesarios del SDK para el TAP o CLICK o lo que se requiera

- Se decide crear una segunda aplicación o Widget que comparta la misma fuente de datos local de personajes ya creada. ¿Qué  cambios  ejecutarías en el proyecto?

ℹ️ La verdad que hace bastante tiempo que no lo hago, supongo que con las nuevas versiones de iOS habrán salido más formas. Hasta donde yo sé:
    * Para compartir datos con aplicaciones del mismo desarrollador, o widget aunque sea de la misma aplicación, yo lo haria
        - 1. Usando UserDefauls compartido. 
        
            ```swift
        //  let sharedDefaults = UserDefaults(suiteName: group.com.vueling")
            
        - 2. en este caso ya que esta app usa SwiftData y actualmente se esta creando el archivo .sqlite en una carpeta en concreto, podriamos cambiar la ruta de mi codigo
        
            ```swift
        //  let storeURL = supportURL.appending(path: "default.store")
            
            usando el containerPublico de aplicaciones creadas por el desarrollador ejemplo
            
            ```swift
        // let sharedDefaults = UserDefaults(suiteName: "group.com.vueling")
        
        > **Nota:** Faltaría más codigo pero guardando la .db en una ruta en la que nuestras apps tengan acceso, podriamos aprovechar datos descargados y compartir el fichero
        
        Aunque para esta solución 2, y en caso que en vez de Widgets sean Apps distintas, tendriamos que tener cuidado con el schemeVersion, ya que si la App B (recien descargada o actualizada) no coincide con la App C pq no ha hecho el update, podria crashear o tendriamos que montar algun sistema de "update". En esta App, yo para evitar el crash, he optado x eliminar el archivo .db y volver a crearlo, aunque existen otras maneras de gestionar el cambio de versiones




