include: "../base/dim_whitelabel_resellers.view.lkml"
view: +dim_whitelabel_resellers {

##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-07-22
## Updated date: yyyy-mm-dd


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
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

  dimension: is_client_ai_enabled {
    type: yesno
    sql: contains(${profile_types_ai_enabled},'client') ;;
    group_label: "AI enablement info"
    description: "Yes if client user type is enabled with Deel AI."
  }

  dimension: is_contractor_ai_enabled {
    type: yesno
    sql: contains(profile_types_ai_enabled,'contractor') ;;
    group_label: "AI enablement info"
    description: "Yes if contractor user type is enabled with Deel AI"
  }

  dimension: is_eor_ai_enabled {
    type: yesno
    sql: contains(${profile_types_ai_enabled},'eor') ;;
    group_label: "AI enablement info"
    description: "Yes if eor user type is enabled with Deel AI"
  }

  dimension: is_ic_ai_enabled {
    type: yesno
    sql: contains(profile_types_ai_enabled,'ic') ;;
    group_label: "AI enablement info"
    description: "Yes if IC user type is enabled with Deel AI"
  }

  dimension: is_gp_ai_enabled {
    type: yesno
    sql: contains(${profile_types_ai_enabled},'gp') ;;
    group_label: "AI enablement info"
    description: "Yes if GP user type is enabled with Deel AI"
  }

  dimension: is_peo_ai_enabled {
    type: yesno
    sql: contains(profile_types_ai_enabled,'peo') ;;
    group_label: "AI enablement info"
    description: "Yes if PEO user type is enabled with Deel AI"
  }

  dimension: is_all_user_type_ai_enabled {
    type: yesno
    sql: ${is_client_ai_enabled} AND
    ${is_contractor_ai_enabled} AND
    ${is_eor_ai_enabled} AND
    ${is_ic_ai_enabled} AND
    ${is_gp_ai_enabled} AND
    ${is_peo_ai_enabled} AND
    ${profile_types_ai_disabled} IS NULL
    ;;
    group_label: "AI enablement info"
    description: "Yes if all user types are enabled with Deel AI"
  }



#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations"
  }

  measure: count_resellers {
    type: count_distinct
    filters: [client_category: "reseller only, white-label reseller"]
    sql: ${organization_id} ;;
    description: "Count distinct number of reseller organizations"
  }

  measure: count_resellers_only_orgs {
    type: count_distinct
    filters: [client_category: "reseller only"]
    sql: ${organization_id} ;;
    description: "Count distinct number of reseller only organizations"
  }

  measure: count_white_label_orgs {
    type: count_distinct
    filters: [is_whitelabel_enabled: "yes"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations enabled white label"
  }

  measure: count_white_label_reseller_orgs {
    type: count_distinct
    filters: [client_category: "white-label reseller"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations that are white-label reseller"
  }

  measure: count_white_label_only_orgs {
    type: count_distinct
    filters: [client_category: "white-label only"]
    sql: ${organization_id} ;;
    description: "Count distinct number of organizations that are white label only"
  }

  measure: count_organizations_with_all_user_types_enabled_with_AI {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "AI enablement info"
    filters: [is_all_user_type_ai_enabled: "yes"]
    description: "Count distinct number of organizations enabled AI for all user types"
  }

  measure: count_organizations_with_at_least_1_user_type_enabled_with_AI {
    type: count_distinct
    sql: ${organization_id} ;;
    group_label: "AI enablement info"
    filters: [is_ai_enabled: "yes"]
    description: "Count distinct number of organizations enabled AI for at least 1 user type"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
