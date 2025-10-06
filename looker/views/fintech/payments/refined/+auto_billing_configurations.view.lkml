include: "../base/auto_billing_configurations.view.lkml"
view: +auto_billing_configurations {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 03/20/25
## Updated date: 03/20/25
## Description: This model is for surfacing the auto billing configuration data in the Analytics database. This dataset is used to power the Looker Auto Billing Configurations explore.


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
    set: drill_details {
      fields: [
        created_time,
        payment_method,
        organization_id,
        notification_type,
        include_contract_types,
        include_group_type,
        auto_billing_configuration_id,
        billing_schedule_frequency,
        product_types,
        is_paygroup
      ]
    }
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
  measure: count {
    type: count
    drill_fields: [drill_details*]
    description: "Count of auto billing configurations"
  }

  measure: count_unique_organizations {
    type: count_distinct
    sql:  ${organization_id} ;;
    drill_fields: [drill_details*]
    description: "Count of unique organizations"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

  }
