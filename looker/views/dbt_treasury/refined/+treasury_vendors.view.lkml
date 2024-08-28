include: "/looker/views/dbt_treasury/base/treasury_vendors.view.lkml"

view: +treasury_vendors {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-08-27
## Updated date: 2024-08-27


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

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_vendor_bank_accounts {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of vendor_bank_account_id"
    sql: ${vendor_bank_account_id} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
