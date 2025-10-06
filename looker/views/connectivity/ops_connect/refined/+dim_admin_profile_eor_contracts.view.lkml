include: "../base/dim_admin_profile_eor_contracts.view.lkml"

view: +dim_admin_profile_eor_contracts {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 2025-02-13
## Updated date: 2025-02-13
## Description: Metrics on relationship between admin profiles (HRX managers) and eor contracts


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
  measure: eor_contracts {
    type: count_distinct
    sql: ${eor_contract_id};;
    description: "Count of distinct EOR contracts"
    value_format_name: decimal_0
  }
}
