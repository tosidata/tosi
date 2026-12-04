test_that("description sections expose read-only source text and extensible types", {
  section <- TosiDescriptionSection$new(
    "Survey estimates.",
    title = "Methodology",
    type = "source-methodology"
  )
  expect_r6_class(section, "TosiDescriptionSection")
  expect_identical(section$text, "Survey estimates.")
  expect_identical(section$title, "Methodology")
  expect_identical(section$type, "source-methodology")
  expect_identical(
    section$as_list(),
    list(
      text = "Survey estimates.",
      title = "Methodology",
      type = "source-methodology"
    )
  )
  expect_error(section$text <- "Changed", "read-only")
  expect_error(section$title <- "Changed", "read-only")
  expect_error(section$type <- "notes", "read-only")
  expect_error(section$text[[1]] <- "Changed", "read-only")
  expect_identical(section$text, "Survey estimates.")

  unclassified <- TosiDescriptionSection$new("Limitations: mixed source prose.")
  expect_null(unclassified$title)
  expect_null(unclassified$type)
  expect_identical(
    unclassified$as_list(),
    list(text = "Limitations: mixed source prose.")
  )
})

test_that("description sections require scalar strings and preserve source values", {
  expect_error(TosiDescriptionSection$new(), "text", class = "rlang_error")
  expect_error(TosiDescriptionSection$new(NULL), "text", class = "rlang_error")
  for (invalid in list(NA_character_, character(0), c("A", "B"), 1)) {
    expect_error(
      TosiDescriptionSection$new(invalid),
      "text",
      class = "rlang_error"
    )
    expect_error(
      TosiDescriptionSection$new("Text", title = invalid),
      "title",
      class = "rlang_error"
    )
    expect_error(
      TosiDescriptionSection$new("Text", type = invalid),
      "type",
      class = "rlang_error"
    )
  }

  empty <- TosiDescriptionSection$new("", title = "", type = "")
  expect_identical(empty$as_list(), list(text = "", title = "", type = ""))
  literal <- TosiDescriptionSection$new(
    "  Text\n",
    title = " Title ",
    type = " new-type "
  )
  expect_identical(
    literal$as_list(),
    list(text = "  Text\n", title = " Title ", type = " new-type ")
  )
})
