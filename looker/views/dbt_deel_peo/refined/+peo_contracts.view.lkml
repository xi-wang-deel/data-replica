include: "/looker/views/dbt_deel_peo/base/peo_contracts.view.lkml"
view: +peo_contracts {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/25/23;;
## Updated date:10/25/23;;
## Description: This is refined view for PEO contracts model.


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      deel_contract_id,
      deel_contract_oid,
      admin_dash_link,
      legal_company_name_clean,
      first_name,
      last_name,
      admin_contract_status,
      prism_contract_status,
      peo_start_date,
      start_date_in_past_or_future,
      has_additional_details_submitted,
      has_bank_details_submitted,
      has_all_mandatory_compliance_documents_submitted,
      has_all_mandatory_compliance_documents_required_before_start,
      mandatory_compliance_documents_submitted_vs_required,
      mandatory_compliance_documents_submitted_vs_required_within_30_days,
      mandatory_compliance_documents_submitted_vs_required_before_start,
      missing_compliance_documents_titles_required_before_start,
      has_i9_section2_representative_elected,
      has_i9_section2_submitted_by_representative
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: dynamic_timeframe_created {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - created date."
  }

  dimension: dynamic_timeframe_peo_start {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${peo_start_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${peo_start_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${peo_start_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - PEO start date."
  }

  dimension: start_date_in_past_or_future {
    type: string
    group_label: "Contract details"
    sql:
      case
        when ${peo_start_date} <= current_date() THEN 'past or today'
        when ${peo_start_date} > current_date() + interval '10 days' THEN 'future not at risk'
        else 'future at risk'
      end ;;
    description: "Dimension indicates if expected PEO start date in the past or today or is in the future.
    If start date of PEO contract is within 10 calendar days from now, then it is at risk."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_peo_contracts {
    type: count_distinct
    label: "Count PEO contracts"
    sql: ${deel_contract_id} ;;
    drill_fields: [detail*]
    description: "Count PEO contracts"
  }

  measure: count_peo_clients {
    type: count_distinct
    label: "Count PEO clients"
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count PEO clients"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
