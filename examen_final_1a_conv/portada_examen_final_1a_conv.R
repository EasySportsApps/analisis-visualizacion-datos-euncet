# =============================================================================
# PORTADA EXAMEN FINAL 1a CONVOCATORIA
# Análisis y Visualización de Datos - Euncet Business School (UPC)
#
# Este script lo carga el .Rmd del examen. Genera los estilos, la cabecera con
# el logo, las tablas de la portada (HTML o PDF según el formato de salida) y
# el salto de página. Para cambiar fecha, instrucciones, material o
# puntuaciones, edita solo la lista `datos_examen`.
# =============================================================================

# Todo va dentro de local() para no dejar variables auxiliares en el entorno
# del estudiante (solo se aplican las opciones globales de knitr).
local({

  url_repo <- "https://raw.githubusercontent.com/EasySportsApps/analisis-visualizacion-datos-euncet/main/examen_final_1a_conv/"

  # Opciones globales fragmentos código: ocultar mensajes y avisos
  knitr::opts_chunk$set(message = FALSE, warning = FALSE)

  # Figuras combinadas (plot_grid(), ggarrange(), grid.arrange(), wrap_plots() o
  # patchwork con operadores, p. ej., plot_1 + plot_2): más anchas para que los
  # títulos y subtítulos de cada gráfico no se corten
  knitr::opts_hooks$set(fig.width = function(options) {
    codigo <- paste(options$code, collapse = "\n")
    nombre <- "[\\s(]*[A-Za-z.][A-Za-z0-9._]*[\\s)]*"
    patchwork <- paste0("(?m)^", nombre, "([+|/]", nombre, ")+$")
    if (grepl("plot_grid\\(|ggarrange\\(|grid\\.arrange\\(|wrap_plots\\(", codigo) ||
        grepl(patchwork, codigo, perl = TRUE)) {
      options$fig.width <- 10.5
      options$fig.height <- 5
      # En PDF, las figuras combinadas ocupan todo el ancho de la página
      if (knitr::is_latex_output()) options$out.width <- "100%"
    }
    options
  })

  # Python: corregir que se pierda la salida (print(), valores...) después de
  # escribir "_ = plt...", "_ = sns..." u otra asignación a "_". reticulate usa
  # "_" para saber cuál es el último valor y, si es un gráfico, descarta la
  # salida de texto. Aquí se lee el último valor real (builtins._), que
  # reticulate reinicia antes de cada instrucción, en lugar de la variable "_"
  # del estudiante.
  if (requireNamespace("reticulate", quietly = TRUE)) {
    try(utils::assignInNamespace("py_last_value", function() {
      tryCatch(reticulate::py_eval("__import__('builtins').__dict__.get('_')", convert = FALSE),
               error = function(e) reticulate::py_none())
    }, ns = "reticulate"), silent = TRUE)
  }

  # PDF: gráficos al 60 % del ancho de la página y centrados, para que ocupen
  # menos espacio y no queden solos en una página
  if (knitr::is_latex_output()) knitr::opts_chunk$set(out.width = "60%", fig.align = "center")

  # -----------------------------------------------------------------------------
  # DATOS EXAMEN (editar aquí)
  # -----------------------------------------------------------------------------

  datos_examen <- list(
    asignatura = "Análisis y Visualización de Datos",
    modalidad  = "Presencial",
    profesor   = "Raúl Hileno González",
    fecha      = "Martes 12/01/2027, 9:15-11:15 h",
    grupo      = "G1P-BCD",
    grado      = "Grado en Gestión y Digitalización en el Deporte",
    duracion   = "2 horas",
    instrucciones_generales = c(
      "Colocar encima de la mesa el DNI, NIE, pasaporte o carné de conducir o de estudiante de la UPC.",
      "No está permitido tener teléfonos ni relojes inteligentes.",
      "No está permitido salir del aula durante el examen.",
      "Entregar **todos** los documentos del examen antes de salir del aula.",
      "Cualquier irregularidad o acción sospechosa de prácticas deshonestas en la realización del examen comportará la invalidación del examen de las personas implicadas y la asignatura quedará suspendida con un 0, sin posibilidad de presentarse a la 2ª convocatoria."
    ),
    # Formato admitido en los textos: **negrita**, *cursiva*, `código` y enlaces https://...
    # (para dejar un campo pendiente, usa NULL: saldrá "A rellenar por el profesor")
    # Para viñetas de segundo nivel, usa list() y pon las subviñetas en sub = c(...)
    # justo después de la viñeta de la que dependen
    instrucciones_especificas = list(
      "Entra en el campus virtual (https://campus.myeuncet.com/).",
      "Accede a la asignatura *Análisis y Visualización de Datos*.",
      "Ve a la sección *Material de la asignatura*.",
      "Descarga el archivo `examen_nombre_apellidos.Rmd`.",
      "Crea una carpeta nueva en tu escritorio llamada `examen_nombre_apellidos`.",
      "Guarda todos los archivos del examen en la carpeta creada.",
      "Abre el archivo `examen_nombre_apellidos.Rmd` desde la carpeta creada.",
      "Realiza el examen leyendo atentamente el enunciado de cada ejercicio.",
      "Renderiza el archivo `examen_nombre_apellidos.Rmd` a formato HTML.",
      "Comprime la carpeta `examen_nombre_apellidos` y envíala al profesor con los siguientes archivos:",
      sub = c(
        "`examen_nombre_apellidos.Rmd`",
        "`examen_nombre_apellidos.html`",
        "`conversation-export.html`"
      ),
      "Antes de comprimir, sustituye `nombre_apellidos` por tu nombre y apellidos.",
      "Entrega también el examen en papel, indicando solo las funciones utilizadas en cada ejercicio y respondiendo a las preguntas."
    ),
    material = c(
      "Ordenador personal con acceso a Internet",
      "RStudio, Positron o Visual Studio Code con R o Python",
      "R Script o Python Script personal",
      "Material docente del campus virtual"
    ),
    puntuaciones = c(
      "El examen consta de 10 ejercicios.",
      "La puntuación de cada ejercicio se indica al lado de su título.",
      "La puntuación mínima del examen es de 0 puntos y la máxima es de 100 puntos.",
      "Si no se entregan todos los documentos del examen, la calificación será de 0 puntos (suspendido).",
      "Cada petición de ayuda se penalizará sobre la puntuación del ejercicio: duda teórica (−5 %), interpretación de un error (−10 %), corrección del código (−15 %), solución de una viñeta (−20 %) o solución completa del ejercicio (−100 %)."
    )
  )

  # -----------------------------------------------------------------------------
  # ESTILOS CSS (solo HTML)
  # -----------------------------------------------------------------------------

  estilos_css <- '
  <style>
  /* Paleta: texto #334155 · rojo corporativo #cc1237 · azul corporativo #107dc1
     código inline #7d0682 · bordes #dee2e6 · fondo claro #f8fafc
     R #246abf · Python #ffdc51 */
  body {
    font-family: system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
    font-size: 16.5px; line-height: 1.5; color: #334155;
    -webkit-font-smoothing: antialiased; -moz-osx-font-smoothing: grayscale;
  }
  p { color: #334155; }
  ul, ol { padding-left: 1.1em; }
  a { color: #107dc1; text-decoration: none; word-break: break-all; }
  a:hover { text-decoration: underline; }
  table { display: block; max-width: 100%; overflow-x: auto; font-size: 14px; }
  /* Estilos portada examen */
  table.portada { display: table; border-collapse: collapse; margin: 0 0 1.2em 0; font-size: 14px; color: #334155; }
  table.portada td { border: 1px solid #334155; padding: 4px 8px; vertical-align: top; }
  table.portada td.etiqueta { font-weight: bold; text-transform: uppercase; white-space: nowrap; }
  table.portada ul { margin: 0; }
  table.portada td code { font-size: 13px; line-height: 1; padding: 0 0.1em; }
  table.portada p { margin: 0.6em 0 0 0; }
  img.logo-examen { margin-top: 25px; margin-bottom: 10px; } /* Separación logo cabecera */
  .pendiente { color: #cc1237; font-style: italic; font-weight: bold; }
  /* Títulos de ejercicio (nivel 1) y subtítulos (nivel 2) */
  h1, h2, h3 { font-family: inherit; letter-spacing: -0.02em; }
  h1 {
    font-size: 30px; font-weight: bold; color: #cc1237; margin: 1.8em 0 0.7em 0;
    display: flex; align-items: center; gap: 0.6em; flex-wrap: wrap;
  }
  h1 .puntos {
    font-size: 14px; font-weight: bold; color: #ffffff; background: #cc1237;
    border-radius: 999px; padding: 0.25em 0.8em; white-space: nowrap; letter-spacing: 0;
  }
  h2 { font-size: 24px; font-weight: 600; color: #107dc1; margin-top: 1.6em; }
  /* Código inline (texto entre comillas invertidas en enunciados) */
  code {
    font-family: SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace;
  }
  p code, li code, td code {
    color: #7d0682; background: transparent; padding: 0 0.15em; font-size: 14.5px;
    white-space: nowrap; word-break: normal; /* no partir código breve a mitad de palabra */
  }
  /* Fragmentos de código fuente (R y Python) */
  pre.r, pre.python, pre.sourceCode {
    background: #f8fafc; border: 1.5px solid #dee2e6; border-left: 4px solid #246abf;
    border-radius: 6px; padding: 12px 14px; margin: 0.8em 0 1em 0;
  }
  pre.python { border-left-color: #ffdc51; }
  /* Sangría de fragmentos y resultados alineada con el texto de las viñetas */
  .section pre.r, .section pre.python, .section pre.sourceCode, .section pre:not([class]) { margin-left: 1.1em; }
  /* Misma sangría para tablas, textos y gráficos de salida (p. ej., skim() de R) */
  .section > table:not(.portada), .section > p { margin-left: 1.1em; max-width: calc(100% - 1.1em); }
  pre.r code, pre.python code {
    background: transparent; border: 0; padding: 0; color: #334155; font-size: 14.5px;
    white-space: pre-wrap; word-break: break-all;
  }
  /* Salida de los fragmentos (resultados) */
  /* Sin partir líneas (las tablas de texto como skim() se verían rotas):
     letra algo menor y barra de desplazamiento horizontal si no cabe */
  pre:not([class]) {
    background: #ffffff; border: 1.5px dashed #dee2e6; border-radius: 6px; padding: 10px 14px; margin: -0.4em 0 1em 0;
    white-space: pre; word-break: normal; word-wrap: normal; overflow-x: auto;
  }
  pre:not([class]) code { color: #64748b; font-size: 12px; line-height: 1.3; white-space: pre; word-break: normal; word-wrap: normal; }
  /* Colores sintaxis */
  .hljs-comment, .hljs-quote { color: #64748b; font-style: italic; }
  .hljs-keyword, .hljs-selector-tag, .hljs-built_in, .hljs-literal { color: #cc1237; }
  .hljs-string, .hljs-regexp { color: #2e8b57; }
  .hljs-number { color: #107dc1; }
  .hljs-title, .hljs-function .hljs-title, .hljs-name { color: #7d0682; }
  .hljs-params, .hljs-variable, .hljs-attr { color: #246abf; }
  </style>
  '

  # -----------------------------------------------------------------------------
  # GENERACIÓN PORTADA (no hace falta modificar)
  # -----------------------------------------------------------------------------

  es_html <- knitr::is_html_output()

  # Ancho de salida de Python (skim() de skimpy y otras salidas de rich):
  # 115 caracteres en HTML y 105 en PDF. Así no hace falta os.environ["COLUMNS"]
  # en el .Rmd (si el estudiante lo pone, su valor tiene prioridad).
  Sys.setenv(COLUMNS = if (es_html) "115" else "105")
  # Si Python ya estaba iniciado en esta sesión, actualizar también su variable
  if (requireNamespace("reticulate", quietly = TRUE) &&
      isTRUE(tryCatch(reticulate::py_available(initialize = FALSE), error = function(e) FALSE))) {
    try(reticulate::py_run_string(sprintf('import os; os.environ["COLUMNS"] = "%s"',
                                          Sys.getenv("COLUMNS"))), silent = TRUE)
  }
  if (es_html) {
    cat("```{=html}\n", estilos_css, "\n```\n\n", sep = "")
    # Mostrar "(X puntos)" de los títulos como una etiqueta destacada
    cat('```{=html}
<script>
document.addEventListener("DOMContentLoaded", function () {
  document.querySelectorAll("h1").forEach(function (h) {
    h.innerHTML = h.innerHTML.replace(/\\s*\\((\\d+(?:[.,]\\d+)?)\\s*(puntos?)\\)\\s*$/i,
      \' <span class="puntos">$1 $2</span>\');
  });
});
</script>
```\n\n')
  } else {
    # PDF: aspecto similar al HTML
    #  - Fuente sin serifa (Segoe UI en Windows, Helvetica Neue en macOS, Arial;
    #    si no hay ninguna, la sans de LaTeX) y fuente de código Consolas/Menlo
    #  - Texto alineado a la izquierda (sin justificar)
    #  - Viñetas: punto (nivel 1) y círculo (nivel 2), con sangría y espaciado moderados
    #  - Código dentro del texto en color lila, como en el HTML
    #  - Código de los fragmentos en letra más pequeña que el texto (Python aún más)
    #  - Enlaces en azul corporativo y con la misma fuente que el texto
    #  - Títulos de ejercicio en rojo corporativo; cada título # empieza en página nueva,
    #    salvo el primero y el Ejercicio 1 (que va justo después de "Importante")
    cat(r"(```{=latex}
\definecolor{euncet}{HTML}{CC1237}
\IfFontExistsTF{Segoe UI}{\setmainfont{Segoe UI}}{%
  \IfFontExistsTF{Helvetica Neue}{\setmainfont{Helvetica Neue}}{%
    \IfFontExistsTF{Arial}{\setmainfont{Arial}}{\renewcommand{\familydefault}{\sfdefault}}}}
\IfFontExistsTF{Consolas}{\setmonofont{Consolas}}{%
  \IfFontExistsTF{Menlo}{\setmonofont{Menlo}}{}}
\normalfont
\raggedright
\setlist[itemize]{leftmargin=1.4em, itemsep=0.3em, parsep=0pt, topsep=0.4em}
\setlist[itemize,1]{label=\textbullet}
\setlist[itemize,2]{label=$\circ$}
\definecolor{codigoinline}{HTML}{7D0682}
\definecolor{enlace}{HTML}{107DC1}
\urlstyle{same}
\let\textttoriginal\texttt
\renewcommand{\texttt}[1]{\textcolor{codigoinline}{\textttoriginal{#1}}}
% Código de los fragmentos en letra más pequeña que el texto de las viñetas
% (R en \small y Python en \footnotesize; el tamaño lo cambia el hook "source")
\newcommand{\tamcodigo}{\small}
\RecustomVerbatimEnvironment{Highlighting}{Verbatim}{commandchars=\\\{\},fontsize=\tamcodigo}
\makeatletter
\renewcommand\section{\@startsection{section}{1}{\z@}{-5.5ex \@plus -1ex \@minus -.2ex}{2.3ex \@plus .2ex}{\normalfont\Large\bfseries\color{euncet}}}
% \necesitolineas{n}: si no caben n líneas en lo que queda de página, salta a la siguiente
\newcommand{\necesitolineas}[1]{\par\penalty-100\begingroup
  \setlength{\dimen@}{#1\baselineskip}\dimen@ii\pagegoal\advance\dimen@ii-\pagetotal
  \ifdim\dimen@>\dimen@ii\ifdim\dimen@ii>\z@\vfil\fi\break\fi\endgroup}
% Enlaces en azul: la plantilla de Pandoc los deja en negro (hidelinks), así que se activa el color aquí
\def\Hy@colorlink#1{\begingroup\HyColor@UseColor#1}
\def\Hy@endcolorlink{\endgroup}
\hypersetup{urlcolor=enlace, linkcolor=enlace}
\makeatother
```
)")
    cat("\n")

    # PDF: partir las líneas de código y de resultados demasiado largas para que
    # no se salgan del margen (solo afecta a cómo se muestran, no a la ejecución).
    # Los resultados van en letra más pequeña para que quepan tablas anchas.
    ancho_codigo_pdf <- 92
    ancho_codigo_python_pdf <- 104
    ancho_salida_pdf <- 108
    options(width = ancho_salida_pdf - 3)
    # Código: se corta en el último espacio antes del límite (sin partir palabras)
    # y la continuación se sangra 2 espacios más que la línea original; si no hay
    # ningún espacio en la segunda mitad (p. ej., una URL larga), se corta por
    # caracteres. Resultados (tablas de texto): se siguen cortando por caracteres.
    partir_lineas <- function(x, ancho, palabras = TRUE) {
      lineas <- unlist(strsplit(paste(x, collapse = "\n"), "\n", fixed = TRUE))
      unlist(lapply(lineas, function(l) {
        n <- nchar(l)
        if (is.na(n) || n <= ancho) return(l)
        if (!palabras) {
          inicios <- seq(1, n, by = ancho)
          return(substring(l, inicios, pmin(inicios + ancho - 1, n)))
        }
        sangria <- paste0(sub("^(\\s*).*$", "\\1", l), "  ")
        trozos <- character(0)
        resto <- l
        while (nchar(resto) > ancho) {
          espacios <- gregexpr(" ", substr(resto, 1, ancho + 1), fixed = TRUE)[[1]]
          espacios <- espacios[espacios > nchar(sangria) + 1]
          # Sin espacios útiles (o solo al principio, p. ej., antes de una URL): cortar por caracteres
          corte <- if (length(espacios) > 0 && max(espacios) > ancho / 2) max(espacios) else ancho + 1
          trozos <- c(trozos, sub("\\s+$", "", substr(resto, 1, corte - 1)))
          resto <- paste0(sangria, sub("^\\s+", "", substr(resto, corte, nchar(resto))))
        }
        c(trozos, resto)
      }))
    }
    hook_codigo <- knitr::knit_hooks$get("source")
    hook_salida <- knitr::knit_hooks$get("output")
    # PDF: no partir un fragmento (código + resultados) entre dos páginas si cabe
    # entero en una; si no cabe en lo que queda de página, empieza en la siguiente.
    # Se hace sobre el documento completo: cada bloque de código fuente junto con
    # los bloques de resultados que lo siguen se mide y se protege. Los grupos más largos que una
    # página sí se parten.
    max_lineas_pagina <- 48
    knitr::knit_hooks$set(document = function(x) {
      lineas <- unlist(strsplit(paste(x, collapse = "\n"), "\n", fixed = TRUE))

      # Saltos de página antes de cada título de nivel 1 (# ...), excepto el
      # primero (la portada ya termina con salto) y el "Ejercicio 1"
      dentro_bloque <- FALSE
      n_titulos <- 0
      con_saltos <- character(0)
      for (l in lineas) {
        if (grepl("^```", l)) dentro_bloque <- !dentro_bloque
        if (!dentro_bloque && grepl("^# ", l)) {
          n_titulos <- n_titulos + 1
          if (n_titulos > 1 && !grepl("^#\\s+Ejercicio\\s+1\\b", l)) {
            con_saltos <- c(con_saltos, "", "```{=latex}", "\\clearpage", "```", "")
          }
        }
        con_saltos <- c(con_saltos, l)
      }
      lineas <- con_saltos

      es_apertura <- function(l) grepl("^```", l) && !grepl("^```\\s*\\{=", l)
      es_relleno <- function(l) !nzchar(trimws(l)) || l %in% c("\\begingroup\\footnotesize", "\\endgroup")
      salida <- character(0)
      i <- 1
      n_total <- length(lineas)
      while (i <= n_total) {
        if (!es_apertura(lineas[i])) { salida <- c(salida, lineas[i]); i <- i + 1; next }
        # Recorrer el grupo de bloques seguidos (separados solo por líneas vacías)
        inicio <- i; fin <- i; alto <- 0; k <- i
        repeat {
          if (k > n_total || !es_apertura(lineas[k])) break
          # Un nuevo bloque de código fuente (```r, ```python...) empieza otro grupo
          if (k > inicio && grepl("^```\\s*[{]?[A-Za-z]", lineas[k])) break
          cierre <- k + 1
          while (cierre <= n_total && !grepl("^```\\s*$", lineas[cierre])) cierre <- cierre + 1
          alto <- alto + (cierre - k - 1) + 2
          fin <- min(cierre, n_total)
          k <- fin + 1
          while (k <= n_total && es_relleno(lineas[k])) k <- k + 1
        }
        # Conservar las líneas de relleno finales fuera del grupo
        if (alto > 0 && alto <= max_lineas_pagina) {
          salida <- c(salida, "", paste0("\\necesitolineas{", alto, "}"), "")
        }
        salida <- c(salida, lineas[inicio:fin])
        i <- fin + 1
      }
      paste(salida, collapse = "\n")
    })

    knitr::knit_hooks$set(
      source = function(x, options) {
        if (identical(options$engine, "python")) {
          # Python: letra más pequeña (\footnotesize) y líneas algo más largas
          paste0("\n\n\\begingroup\\renewcommand{\\tamcodigo}{\\footnotesize}\n",
                 hook_codigo(partir_lineas(x, ancho_codigo_python_pdf), options),
                 "\n\\endgroup\n\n")
        } else {
          hook_codigo(partir_lineas(x, ancho_codigo_pdf), options)
        }
      },
      output = function(x, options) paste0(
        "\n\n\\begingroup\\footnotesize\n",
        hook_salida(paste0(paste(partir_lineas(x, ancho_salida_pdf, palabras = FALSE), collapse = "\n"), "\n"), options),
        "\n\\endgroup\n\n")
    )
  }

  # Leer el valor asignado a una variable en cualquier fragmento del .Rmd
  # (knitr ya conoce el código de todos los fragmentos antes de ejecutarlos,
  # así que no importa ni la posición ni la etiqueta del fragmento).
  # Se usa la PRIMERA asignación encontrada: si alguien añade más abajo otra
  # línea "calificacion <- ...", no sustituye a la del profesor.
  leer_variable <- function(variable) {
    patron <- paste0("^\\s*", variable, "\\s*(<-|=)")
    valor <- NULL
    for (codigo in knitr::knit_code$get()) {
      for (linea in grep(patron, codigo, value = TRUE)) {
        entorno <- new.env()
        try(eval(parse(text = linea), envir = entorno), silent = TRUE)
        if (exists(variable, envir = entorno, inherits = FALSE)) return(get(variable, envir = entorno))
      }
    }
    valor
  }

  # Nombre estudiante (lo escribe el estudiante en: nombre_estudiante <- "...")
  estudiante <- leer_variable("nombre_estudiante")
  estudiante <- if (is.null(estudiante)) "" else trimws(paste(estudiante, collapse = " "))
  if (is.na(estudiante) || estudiante == "Nombre y apellidos") estudiante <- ""

  # Calificación 0-100 sin decimales (la pone el profesor en: calificacion <- ...)
  # NA o vacío = casilla en blanco; valor no válido = aviso en rojo
  nota_texto <- ""
  nota <- suppressWarnings(as.numeric(leer_variable("calificacion")[1]))
  if (length(nota) == 1 && !is.na(nota)) {
    nota_texto <- if (nota >= 0 && nota <= 100 && nota == round(nota)) {
      format(nota, scientific = FALSE)
    } else if (es_html) {
      '<span class="pendiente">No válida</span>'
    } else {
      "\\textcolor{red}{\\textbf{\\textit{No válida}}}"
    }
  }

  # Control de renderizado: usuario del sistema y fecha/hora en que se renderiza
  usuario_sistema <- unname(Sys.info()["user"])
  if (is.null(usuario_sistema) || is.na(usuario_sistema)) usuario_sistema <- ""
  hora_render <- format(Sys.time(), "%d/%m/%Y %H:%M:%S %Z")

  # Logo cabecera: se descarga de GitHub si no está en la carpeta del .Rmd
  logo <- "logo_euncet_upc_examen_final_1a_conv.png"
  if (!file.exists(logo)) {
    try(download.file(paste0(url_repo, logo), logo, mode = "wb", quiet = TRUE), silent = TRUE)
  }

  # Escapar caracteres especiales y convertir **negrita** según formato salida
  formatear <- function(x) {
    # Formato admitido: **negrita** (subrayada), *cursiva*, `código` y enlaces https://...
    if (es_html) {
      x <- gsub("&", "&amp;", x, fixed = TRUE)
      x <- gsub("<", "&lt;", x, fixed = TRUE)
      x <- gsub(">", "&gt;", x, fixed = TRUE)
      x <- gsub("`([^`]+)`", "<code>\\1</code>", x, perl = TRUE)
      x <- gsub("\\*\\*(.+?)\\*\\*", "<b><u>\\1</u></b>", x, perl = TRUE)
      x <- gsub("\\*(.+?)\\*", "<em>\\1</em>", x, perl = TRUE)
      gsub("(https?://[^\\s()<]+)", "<a href=\"\\1\" target=\"_blank\">\\1</a>", x, perl = TRUE)
    } else {
      # Proteger los enlaces antes de escapar caracteres especiales de LaTeX
      enlaces <- regmatches(x, gregexpr("https?://[^\\s()]+", x, perl = TRUE))
      x <- gsub("https?://[^\\s()]+", "@@ENLACE@@", x, perl = TRUE)
      x <- gsub("\\", "\\textbackslash{}", x, fixed = TRUE)
      x <- gsub("([&%$#_{}])", "\\\\\\1", x)
      x <- gsub("~", "\\textasciitilde{}", x, fixed = TRUE)
      x <- gsub("^", "\\textasciicircum{}", x, fixed = TRUE)
      x <- gsub("`([^`]+)`", "\\\\texttt{\\1}", x, perl = TRUE)
      x <- gsub("\\*\\*(.+?)\\*\\*", "\\\\underline{\\\\textbf{\\1}}", x, perl = TRUE)
      x <- gsub("\\*(.+?)\\*", "\\\\textit{\\1}", x, perl = TRUE)
      for (k in seq_along(x)) {
        for (url in enlaces[[k]]) {
          x[k] <- sub("@@ENLACE@@", paste0("\\url{", url, "}"), x[k], fixed = TRUE)
        }
      }
      x
    }
  }

  # Contenido celda: texto simple, lista de puntos o aviso "a rellenar"
  celda <- function(x, lista = FALSE) {
    if (is.null(x) || length(x) == 0) {
      return(if (es_html) '<span class="pendiente">A rellenar por el profesor</span>'
             else "\\textcolor{red}{\\textbf{\\textit{A rellenar por el profesor}}}")
    }
    if (!is.list(x) && !lista && length(x) == 1) return(formatear(x))
    # Lista de viñetas. Si x es una list(), los elementos llamados "sub" son
    # viñetas de segundo nivel del elemento anterior.
    elementos <- as.list(x)
    nombres <- names(elementos); if (is.null(nombres)) nombres <- rep("", length(elementos))
    items <- character(0)
    for (k in seq_along(elementos)) {
      if (nombres[k] == "sub" && length(items) > 0) {
        sub_items <- formatear(unlist(elementos[[k]]))
        sublista <- if (es_html) paste0("<ul>", paste0("<li>", sub_items, "</li>", collapse = ""), "</ul>")
                    else paste0("\\begin{itemize}[leftmargin=*,nosep,topsep=0pt]",
                                paste0("\\item ", sub_items, collapse = " "), "\\end{itemize}")
        items[length(items)] <- paste0(items[length(items)], sublista)
      } else {
        items <- c(items, formatear(unlist(elementos[[k]])))
      }
    }
    if (es_html) paste0("<ul>", paste0("<li>", items, "</li>", collapse = ""), "</ul>")
    else paste0("\\begin{minipage}[t]{\\linewidth}\\raggedright\\hyphenpenalty=10000\\exhyphenpenalty=10000\\strut\\vspace*{-\\baselineskip}",
                "\\begin{itemize}[leftmargin=*,nosep,topsep=0pt]",
                paste0("\\item ", items, collapse = " "),
                "\\end{itemize}\\vspace{0.15\\baselineskip}\\end{minipage}")
  }

  # Construir tabla con dos columnas (etiqueta | contenido)
  tabla <- function(filas, ancho_etiqueta = "4.6cm") {
    if (es_html) {
      cuerpo <- paste0('<tr><td class="etiqueta">', names(filas), '</td><td>', filas, '</td></tr>',
                       collapse = "\n")
      paste0('<table class="portada">\n', cuerpo, '\n</table>\n')
    } else {
      cuerpo <- paste0("\\textbf{", toupper(names(filas)), "} & ", filas, " \\\\ \\hline",
                       collapse = "\n")
      paste0("{\\small\\renewcommand{\\arraystretch}{1.25}\\noindent\\begin{tabular}{|>{\\raggedright\\arraybackslash\\hyphenpenalty=10000}p{", ancho_etiqueta,
             "}|>{\\raggedright\\arraybackslash}p{\\dimexpr\\linewidth-", ancho_etiqueta,
             "-4\\tabcolsep-3\\arrayrulewidth}|}\n\\hline\n", cuerpo, "\n\\end{tabular}}\n")
    }
  }

  d <- datos_examen

  datos <- c(
    "Asignatura:"         = celda(d$asignatura),
    "Modalidad:"          = celda(d$modalidad),
    "Profesor:"           = celda(d$profesor),
    "Fecha:"              = celda(d$fecha),
    "Nombre estudiante:"  = formatear(estudiante),
    "Grupo clase:"        = celda(d$grupo),
    "Grado:"              = celda(d$grado)
  )

  instrucciones <- c(
    "Duración del examen:"            = celda(d$duracion),
    "Instrucciones generales:"        = celda(d$instrucciones_generales, lista = TRUE),
    "Instrucciones específicas:"      = celda(d$instrucciones_especificas, lista = TRUE),
    "Material que se puede utilizar:" = celda(d$material, lista = TRUE),
    "Puntuaciones:"                   = celda(d$puntuaciones, lista = TRUE)
  )

  calificacion <- if (es_html) {
    paste0('<table class="portada"><tr><td class="etiqueta" style="vertical-align: middle;">Calificación:</td><td style="width: 90px; height: 45px; vertical-align: middle; text-align: center; font-size: 20px; font-weight: bold;">',
           nota_texto, '</td></tr></table>\n')
  } else {
    paste0("\\noindent\\begin{tabular}{|l|l|}\n\\hline\n\\parbox[c][1.1cm][c]{3.1cm}{\\textbf{CALIFICACIÓN:}} & \\parbox[c][1.1cm][c]{2.5cm}{\\centering\\Large\\textbf{",
           nota_texto, "}} \\\\ \\hline\n\\end{tabular}\n")
  }

  salto <- if (es_html) "\n" else "\n\\medskip\n\n"

  if (file.exists(logo)) cat("![](", logo, "){width=100% .logo-examen}\n\n", sep = "")
  # Bloque bruto (raw) para que Pandoc no reinterprete el HTML/LaTeX generado
  formato <- if (es_html) "html" else "latex"
  control <- c(
    "Usuario:"                    = formatear(usuario_sistema),
    "Renderizado:"                = formatear(hora_render)
  )
  cat("```{=", formato, "}\n", tabla(datos), salto, calificacion, salto, tabla(instrucciones), salto, tabla(control),
      "\n```\n", sep = "")

  # Salto de página después de la portada (solo PDF)
  if (!es_html) cat("\n```{=latex}\n\\newpage\n```\n")

})
