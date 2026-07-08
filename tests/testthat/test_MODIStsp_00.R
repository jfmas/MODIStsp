message("MODIStsp Test 0: Gracefully fail on input problems")
test_that(
  "Tests on MODIStsp", {
    skip_on_cran()
    skip_on_travis()

    # wrong path or non-existing opts_file
    expect_error(expect_warning(MODIStsp(opts_file = "", gui = FALSE),
                                "Processing Options file not found"))

    expect_error(expect_warning(MODIStsp(opts_file = "", gui = TRUE),
                                "The specified `.json` options file was not
                                found"))
    # provided options file is not a MODIStsp json options file
    expect_error(MODIStsp(
      opts_file = system.file("ExtData", "MODIStsp_ProdOpts.xml.zip",
                                 package = "MODIStsp"),
      gui = FALSE), "Unable to read the provided options")

    # # Invalid Earthdata Login token for http download
    # # TEST DEACTIVATED because it requires network access to the NASA
    # # Earthdata Cloud (skipped on CRAN/CI).
    # expect_error(MODIStsp(
    #   opts_file = system.file("testdata/test05a.json",
    #                              package = "MODIStsp"),
    #   gui = FALSE, token = "invalid-token", n_retries = 2),
    #   "Earthdata authentication failed")
  })
