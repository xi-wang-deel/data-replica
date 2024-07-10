include: "/looker/views/dbt_admin/base/fact_looker_model_explores.view.lkml"

view: +fact_looker_model_explores {


## Owner:'JAVIER_GAMBOA' ;;
## Created date:05/29/24;;
## Updated date:05/29/24;;
## Description:'Extended Looker Model Explores view';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [model_name, explore_name, explore_label, explore_description, data_owner_email, is_explore_hidden]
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
