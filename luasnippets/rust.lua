local function rust_file(trigger, filename)
  local path = vim.fs.joinpath(vim.fn.stdpath 'config', 'snippets', 'rust', filename .. '.rs')
  return s(trigger, t(vim.fn.readfile(path)))
end

return {
  rust_file('_get_n_vector', 'get_n_vector'),
  rust_file('_get_n_loop', 'get_n_loop'),
  rust_file('_temp', 'ps_template'),
}
