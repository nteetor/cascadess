test_that("examples do not use \\dontrun and cascadess_dependencies() uses interactive()", {
  rd_db <- tryCatch(
    tools::Rd_db("cascadess"),
    error = function(e) {
      man_dir <- test_path("..", "..", "man")
      skip_if_not(dir.exists(man_dir), "Rd sources not available")
      rd_files <- list.files(man_dir, pattern = "[.]Rd$", full.names = TRUE)
      rd_list <- lapply(rd_files, tools::parse_Rd)
      names(rd_list) <- basename(rd_files)
      rd_list
    }
  )

  expect_true("cascadess_dependencies.Rd" %in% names(rd_db))

  for (rd_name in names(rd_db)) {
    ex <- paste(
      utils::capture.output(tools::Rd2ex(rd_db[[rd_name]])),
      collapse = "\n"
    )
    expect_false(
      grepl("## Not run:", ex, fixed = TRUE),
      info = rd_name
    )
  }

  dep_ex <- paste(
    utils::capture.output(tools::Rd2ex(rd_db[["cascadess_dependencies.Rd"]])),
    collapse = "\n"
  )
  expect_match(dep_ex, "if \\(interactive\\(\\)\\)")
  expect_true(is.expression(parse(text = dep_ex)))
})
