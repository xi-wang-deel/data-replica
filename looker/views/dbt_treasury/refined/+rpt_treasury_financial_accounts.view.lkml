include: "/looker/views/dbt_treasury/base/rpt_treasury_financial_accounts.view.lkml"

view: +rpt_treasury_financial_accounts {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-21
## Updated date: 2023-11-21

##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

##################
#---DIMENSIONS---#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_financial_accounts {
    type:  count_distinct
    sql: ${financial_account_id};;
  }

  measure: count_quality_control_flag {
    type:  count_distinct
    description: "Count ${quality_control_flag} = true"
    sql:iff(${quality_control_flag} = true, ${financial_account_id}, null);;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}
}
