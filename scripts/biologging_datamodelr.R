library(dbplyr)
library(dplyr)

source('C:/Users/Allison/Documents/seabiRds_test/biologging_alpa_read_config.R')

dbListTables(con)

site <- con %>%
  tbl("site") 

dep <- con %>%
  tbl("deployments") 

gps <- con %>%
  tbl("gps_data") 

View(gps)

# ----

library(datamodelr)

sQuery <- dm_re_query("postgres")
dm_biologging <- dbGetQuery(con, sQuery) 

dm_mod <- as.data_model(dm_biologging)
dm_mod <- dm_set_key(dm_mod, 'deployments', 'dep_id')
dm_mod <- dm_set_key(dm_mod, 'site', 'site')
dm_mod <- dm_set_key(dm_mod, 'subsite', 'subsite')
dm_mod <- dm_set_key(dm_mod, 'sex', 'metal_band')

dm_mod <- dm_add_reference_(dm_mod, table = 'site', column = 'site', ref = 'deployments', ref_col = 'site')
dm_mod <- dm_add_reference_(dm_mod, table = 'site', column = 'site', ref = 'subsite', ref_col = 'site')
dm_mod <- dm_add_reference_(dm_mod, table = 'subsite', column = 'subsite', ref = 'deployments', ref_col = 'subsite')

dm_mod <- dm_add_reference_(dm_mod, table = 'sex', column = 'metal_band', ref = 'deployments', ref_col = 'metal_band')

dm_mod <- dm_add_reference_(dm_mod, table = 'deployments', column = 'dep_id', ref = 'gps_data', ref_col = 'dep_id')
dm_mod <- dm_add_reference_(dm_mod, table = 'deployments', column = 'dep_id', ref = 'tdr_data', ref_col = 'dep_id')
dm_mod <- dm_add_reference_(dm_mod, table = 'deployments', column = 'dep_id', ref = 'gls_data', ref_col = 'dep_id')
dm_mod <- dm_add_reference_(dm_mod, table = 'deployments', column = 'dep_id', ref = 'tbmu_acc_classified', ref_col = 'dep_id')
dm_mod <- dm_add_reference_(dm_mod, table = 'gps_data', column = 'dep_id', ref = 'tdr_data', ref_col = 'dep_id')
dm_mod <- dm_add_reference_(dm_mod, table = 'gps_data', column = 'dep_id', ref = 'tbmu_acc_classified', ref_col = 'dep_id')
dm_mod <- dm_add_reference_(dm_mod, table = 'gls_data', column = 'dep_id', ref = 'tdr_data', ref_col = 'dep_id')

print(dm_mod)

graph <- dm_create_graph(dm_mod, rankdir = "LR", graph_name = "Biologging Database Diagram")
dm_render_graph(graph)

pdf(file = "figures/biologging_db_diagram.png") 
dm_render_graph(graph)
dev.off()
