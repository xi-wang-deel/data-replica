include: "../base/fact_intryc_disputes.view.lkml"


view: +fact_intryc_disputes {
  ##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/03/21;;
## Updated date:11/03/23;;
## Description:' Table with Intryc evaluations aggregated table. ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [intryc_ticket_id, zendesk_ticket_id, created_at_date, submitted_at_date, criterion_name, disputed_rating_score, proposed_rating_score, is_accepted, dispute_status, dispute_outcome, disputant_email, resolved_by_email,disputant_comment, resolution_comment ]
  }



#}


########################
#------PARAMETERS------#
########################

#{

  parameter: timeframe_picker {
    label: "Timeframe Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
    description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
  }

  dimension: dynamic_timeframe_dispute_created {
    label: "Created Dynamic Timeframe"
    group_label: "2 - Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field created_at. Insert the Timeframe Aggregation Filter to make it work"
  }

#}

########################
#---CUSTOM DIMENSIONS---#
########################

#{


#}

########################
#---CUSTOM MEASURES---#
########################


#{
  measure: count {
    label: "Disputes #"
    group_label: "Count"
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_ZD_tickets {
    label: "ZD tickets #"
    group_label: "Count"
    type: count_distinct
    sql: ${zendesk_ticket_id} ;;
    drill_fields: [detail*]
  }

  measure: avg_disputed_score {
    label: "Disputed Score Avg"
    group_label: "Score"
    type: average
    precision: 2
    value_format: "0.0%"
    sql: ${disputed_rating_score};;
    drill_fields: [detail*]
  }

  measure: avg_proposed_score {
    label: "Proposed Score Avg"
    group_label: "Score"
    type: average
    precision: 2
    value_format: "0.0%"
    sql: ${proposed_rating_score};;
    drill_fields: [detail*]
  }

  measure: number_of_accepted_disputes {
    label: "Disputes Accepted #"
    group_label: "Count"
    type: count
    filters: {
      field: is_accepted
      value: "Yes"
    }
    drill_fields: [detail*]
  }

  measure: acceptance_rate {
    label: "Disputes Accepted %"
    group_label: "Count"
    type: number
    value_format: "0.0%"
    sql: ${number_of_accepted_disputes}* 1.0 /NULLIF(${count},0) ;;
  }

#}

}
