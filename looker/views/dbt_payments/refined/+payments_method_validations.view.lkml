include: "/looker/views/dbt_payments/base/payments_method_validations.view.lkml"
view: +payments_method_validations {


##################
#---VIEW ADMIN---#
##################

## Owner:'Elia Ficapal' ;;
## Created date: 02/02/24 ;;
## Updated date: 02/02/24 ;;
## Description: 'Table for storing the payment method validation outcomes.' ;;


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
    fields: [verification_score_tiers, methods_count
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: verification_score_tiers {
    type: tier
    tiers: [0,10,20,30,40,50,60,70,80,90,100]
    description: "Verification score in tiers of 10: 0,10,20,...,100"
    sql: ${verification_score} ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: methods_count {
    hidden: no
    type: count_distinct
    sql:  ${payment_method_uuid} ;;
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
