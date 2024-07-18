include: "/looker/views/dbt_admin/base/dim_looker_view_fields.view.lkml"

view: +dim_looker_view_fields {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker fields view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [model_name, explore_name, view_original_name, field_category, field_type, field_full_name, field_description, field_sql, is_field_hidden, lookml_link,
            dbt_table_reference, dbt_field_paths, dbt_field_source_nodes, dbt_field_source_table, dbt_is_field_sensitive, usage_count_last_90_days]
  }

#}

##################
#---PARAMETERS---#
##################

#{

#}

##################
#---DIMENSIONS---#
##################


##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    filters: [pk: "-NULL"]
    drill_fields: [detail*]
  }

#}


}
