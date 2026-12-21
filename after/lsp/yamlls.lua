return {
  before_init = function(_, config)
    local schemas = require("schemastore").yaml.schemas()
    schemas.kubernetes = { "**/k8s/**/*.yaml", "**/k8s/**/*.yml", "**/kubernetes/**/*.yaml", "**/kubernetes/**/*.yml" }
    config.settings.yaml.schemas = schemas
  end,
  settings = {
    yaml = {
      schemaStore = { enable = false, url = "" },
      validate = true,
    },
  },
}
