# ---------------------------------------------------------
# functions.R
# Helper functions used by several scripts of the pipeline.
# ---------------------------------------------------------

# ----- List the families of a group (from the raw occurrence files) -----
# Returns the family names, e.g. "Mantellidae" for the file "occ_Mantellidae.txt"
list_families <- function(group) {
  files <- list.files(paste0(folder_occurrences_raw, "/", group), pattern = "^occ_.*\\.txt$")
  families <- sub("^occ_", "", sub("\\.txt$", "", files))
  return(families)
}

# ----- Is an output file up to date? -----
# TRUE if the output file exists and is more recent than all its input files.
# Used to skip families that have already been processed with the current data.
is_up_to_date <- function(output_file, input_files) {
  if (!file.exists(output_file)) {
    return(FALSE)
  }
  return(all(file.mtime(output_file) > file.mtime(input_files)))
}