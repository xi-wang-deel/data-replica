include: "../base/dim_ba_benefit_providers_per_country.view.lkml"
view: +dim_ba_benefit_providers_per_country {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:20/03/2025;;
## Updated date:20/03/2025;;
## Description: This is refined view for dim_ba_benefit_providers_per_country.


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: is_healthcare_available {
    type: yesno
    sql: case when ${global_providers_health} != '' or ${local_providers_health}  != '' then true else false end;;
    description: "Flag (Y/N) indicating whether local or global benefit providers are available in a given country for a given EOR entity."
  }

  dimension: is_life_insurance_available {
    type: yesno
    sql: case when ${global_providers_life} != '' or ${local_providers_life}  != '' then true else false end;;
    description: "Flag (Y/N) indicating whether local or global benefit providers are available in a given country for a given EOR entity."
  }

  dimension: is_pension_available {
    type: yesno
    sql: case when ${global_providers_pension} != '' or ${local_providers_pension}  != '' then true else false end;;
    description: "Flag (Y/N) indicating whether local or global benefit providers are available in a given country for a given EOR entity."
  }

  dimension: is_meal_voucher_available {
    type: yesno
    sql: case when ${global_providers_meal_voucher} != '' or ${local_providers_meal_voucher}  != '' then true else false end;;
    description: "Flag (Y/N) indicating whether local or global benefit providers are available in a given country for a given EOR entity."
  }

  dimension: is_fertility_available {
    type: yesno
    sql: case when ${global_providers_fertility} != '' or ${local_providers_fertility}  != '' then true else false end;;
    description: "Flag (Y/N) indicating whether local or global benefit providers are available in a given country for a given EOR entity."
  }

  dimension: is_mental_health_available {
    type: yesno
    sql: case when ${global_providers_mental_health} != '' or ${local_providers_mental_health}  != '' then true else false end;;
    description: "Flag (Y/N) indicating whether local or global benefit providers are available in a given country for a given EOR entity."
  }




#}

#################
#--- MEASURES ---#
#################

#{

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
