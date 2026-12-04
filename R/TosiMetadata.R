#' Descriptive metadata
#'
#' [tosi_metadata()] returns a `TosiMetadata` containing the title, source,
#' language, version, and optional description and source-reference cards.
#' Fields are read-only; direct and nested replacement fails. Iterate over
#' `$description` and `$source_references` in order or select a member by
#' position; there is no lookup by outer list name. `$description_text()`
#' derives complete source text, including headings, in section order.
#' `$as_list()` projects each collection to an unnamed list of named member
#' records in the same order.
#'
#' `$format()` and `$print()` show a compact summary. Set `details = TRUE`
#' to include the complete source description and compact reference cards,
#' without retrieving the referenced documents.
#'
#' @field connector_id Scalar canonical connector ID vector.
#' @field object_id Scalar canonical object ID vector.
#' @field source_object_id Optional source-native object identifier.
#' @field data_version Finite non-missing scalar `POSIXct` source version.
#' @field lang Natural-language code used by scalar labels.
#' @field title Human-facing object title.
#' @field source_label Human-facing source label.
#' @field description Ordered, unnamed list of [TosiDescriptionSection] objects;
#'   empty when absent. Existing instances are retained without cloning.
#' @field subject_area Optional subject-area label.
#' @field next_update Optional next-update date, timestamp, or string.
#' @field source_references Ordered, unnamed list of [TosiSourceReference]
#'   cards, empty if none are available. The cards contain links, not document
#'   bodies. Existing instances are retained without cloning.
#'
#' @export
TosiMetadata <- R6Class(
  "TosiMetadata",
  portable = FALSE,
  public = list(
    #' @description
    #' Construct a single-language object metadata result.
    #'
    #' @param connector_id Scalar canonical connector ID.
    #' @param object_id Scalar canonical object ID.
    #' @param data_version Finite non-missing scalar `POSIXct` source version.
    #' @param lang Natural-language code used by scalar labels.
    #' @param title Human-facing object title.
    #' @param source_label Human-facing source label.
    #' @param source_object_id Optional source-native object identifier.
    #' @param description `NULL`, one non-missing character string, one
    #'   [TosiDescriptionSection], or an ordered list of sections. `NULL` becomes
    #'   an empty list; text (including `""`) becomes one unclassified section;
    #'   a single section becomes a one-element list. Collections omit `NULL`
    #'   entries and retain section instances, order and repeats. Outer list
    #'   names are ignored; use the section's `title` for a source heading.
    #'   No headings or types are inferred from prose.
    #' @param subject_area Optional subject-area label.
    #' @param next_update Optional next-update date, timestamp, or string.
    #' @param source_references One [TosiSourceReference] card or a list of
    #'   cards. Outer names are ignored; order and repeats are kept.
    #'
    #' @return A new `TosiMetadata` object.
    initialize = function(
      connector_id,
      object_id,
      data_version,
      lang,
      title,
      source_label,
      source_object_id = NULL,
      description = NULL,
      subject_area = NULL,
      next_update = NULL,
      source_references = list()
    ) {
      # Validate before function-position lookup because the accepted formal
      # names shadow the canonical constructor bindings.
      validate_scalar_string(connector_id)
      validate_scalar_string(object_id)
      canonical_connector_id <- connector_id(connector_id)
      canonical_object_id <- object_id(object_id)

      validate_scalar_string(
        source_object_id,
        allow_empty = TRUE,
        allow_null = TRUE,
        arg = "source_object_id"
      )
      validate_required_data_version(data_version, "data_version")
      validate_natural_language(lang, "lang")
      validate_scalar_string(title, arg = "title")
      validate_scalar_string(source_label, arg = "source_label")
      validate_scalar_string(
        subject_area,
        allow_empty = TRUE,
        allow_null = TRUE,
        arg = "subject_area"
      )
      validate_optional_next_update(next_update, "next_update")
      if (inherits(source_references, "TosiSourceReference")) {
        source_references <- list(source_references)
      } else if (
        !is.list(source_references) ||
          !all(map_lgl(source_references, inherits, "TosiSourceReference"))
      ) {
        cli_abort(paste0(
          "{.field source_references} must be a {.cls TosiSourceReference} ",
          "or a list of cards."
        ))
      }

      if (is.null(description)) {
        description <- list()
      } else if (is.character(description)) {
        description <- list(TosiDescriptionSection$new(text = description))
      } else if (inherits(description, "TosiDescriptionSection")) {
        description <- list(description)
      } else {
        if (!is.list(description)) {
          cli_abort(paste0(
            "{.field description} must be text, a {.cls TosiDescriptionSection}, ",
            "or a list of sections."
          ))
        }
        description <- discard(description, is.null)
        if (!all(map_lgl(description, inherits, "TosiDescriptionSection"))) {
          cli_abort(paste0(
            "{.field description} must contain only ",
            "{.cls TosiDescriptionSection} objects."
          ))
        }
      }

      private$.connector_id <- canonical_connector_id
      private$.object_id <- canonical_object_id
      private$.source_object_id <- source_object_id
      private$.data_version <- data_version
      private$.lang <- lang
      private$.title <- title
      private$.source_label <- source_label
      private$.description <- unname(description)
      private$.subject_area <- subject_area
      private$.next_update <- next_update
      private$.source_references <- unname(source_references)

      invisible(self)
    },

    #' @description
    #' Return the metadata as a named list. The description and source-reference
    #' collections are unnamed lists of named records.
    #'
    #' @return A named list containing ordinary metadata, sections and cards.
    as_list = function() {
      list(
        connector_id = self$connector_id,
        object_id = self$object_id,
        source_object_id = self$source_object_id,
        data_version = self$data_version,
        lang = self$lang,
        title = self$title,
        source_label = self$source_label,
        description = map(self$description, \(section) section$as_list()),
        subject_area = self$subject_area,
        next_update = self$next_update,
        source_references = map(
          self$source_references,
          \(reference) reference$as_list()
        )
      )
    },

    #' @description
    #' Extract all source text and supplied headings in section order, without
    #' retrieval, translation or classification.
    #'
    #' @return A scalar character string; `""` when no sections are present.
    description_text = function() {
      sections <- map_chr(self$description, \(section) {
        paste(c(section$title, section$text), collapse = "\n")
      })
      paste(sections, collapse = "\n\n")
    },

    #' @description
    #' Format a compact summary or include the complete source description
    #' and compact reference cards. Description headings and section order
    #' are preserved.
    #'
    #' @param details Include description sections and reference cards.
    #' @return A character vector of display lines.
    format = function(details = FALSE) {
      display_time <- function(value) {
        if (inherits(value, "POSIXt")) {
          base::format(value, "%Y-%m-%d %H:%M:%OS6 UTC", tz = "UTC")
        } else {
          as.character(value)
        }
      }

      c(
        glue("<TosiMetadata> {self$connector_id}/{self$object_id}"),
        glue("Title: {self$title}"),
        glue("Source: {self$source_label}"),
        glue("Language: {self$lang}"),
        glue("Source version: {display_time(self$data_version)}"),
        if (details && !is.null(self$source_object_id)) {
          glue("Source object: {self$source_object_id}")
        },
        if (!is.null(self$subject_area) && nzchar(self$subject_area)) {
          glue("Subject area: {self$subject_area}")
        },
        if (!is.null(self$next_update)) {
          glue("Next update: {display_time(self$next_update)}")
        },
        glue("Description sections: {length(self$description)}"),
        if (details && length(self$description) > 0L) {
          c("", self$description_text())
        },
        glue("Source references: {length(self$source_references)}"),
        if (details) {
          unlist(
            map(self$source_references, \(reference) c("", reference$format())),
            use.names = FALSE
          )
        }
      )
    },

    #' @description
    #' Print the formatted metadata without retrieving referenced documents.
    #'
    #' @param ... Arguments passed to `$format()`.
    #' @return The metadata object, invisibly.
    print = function(...) {
      cat(self$format(...), sep = "\n")
      invisible(self)
    }
  ),
  private = list(
    .connector_id = NULL,
    .object_id = NULL,
    .source_object_id = NULL,
    .data_version = NULL,
    .lang = NULL,
    .title = NULL,
    .source_label = NULL,
    .description = NULL,
    .subject_area = NULL,
    .next_update = NULL,
    .source_references = NULL
  ),
  active = list(
    connector_id = function(value) {
      if (!missing(value)) {
        cli_abort("{.field connector_id} is read-only.")
      }
      private$.connector_id
    },
    object_id = function(value) {
      if (!missing(value)) {
        cli_abort("{.field object_id} is read-only.")
      }
      private$.object_id
    },
    source_object_id = function(value) {
      if (!missing(value)) {
        cli_abort("{.field source_object_id} is read-only.")
      }
      private$.source_object_id
    },
    data_version = function(value) {
      if (!missing(value)) {
        cli_abort("{.field data_version} is read-only.")
      }
      private$.data_version
    },
    lang = function(value) {
      if (!missing(value)) {
        cli_abort("{.field lang} is read-only.")
      }
      private$.lang
    },
    title = function(value) {
      if (!missing(value)) {
        cli_abort("{.field title} is read-only.")
      }
      private$.title
    },
    source_label = function(value) {
      if (!missing(value)) {
        cli_abort("{.field source_label} is read-only.")
      }
      private$.source_label
    },
    description = function(value) {
      if (!missing(value)) {
        cli_abort("{.field description} is read-only.")
      }
      private$.description
    },
    subject_area = function(value) {
      if (!missing(value)) {
        cli_abort("{.field subject_area} is read-only.")
      }
      private$.subject_area
    },
    next_update = function(value) {
      if (!missing(value)) {
        cli_abort("{.field next_update} is read-only.")
      }
      private$.next_update
    },
    source_references = function(value) {
      if (!missing(value)) {
        cli_abort("{.field source_references} is read-only.")
      }
      private$.source_references
    }
  )
)
