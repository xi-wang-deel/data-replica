include: "/looker/views/dbt_admin/base/fact_looker_look_fields.view.lkml"

view: +fact_looker_look_fields {

## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker Looks Usage Fields view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [look_id, model_name, explore_name, look_title, field_full_name, field_usage_category]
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
    drill_fields: [detail*]
  }

#}


}
