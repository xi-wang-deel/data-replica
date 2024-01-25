include: "/looker/views/dbt_eor/base/dim_eor_contracts.view.lkml"
view: +dim_eor_contracts {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:25/01/24;;
## Updated date:25/01/24;;
## Description: This table extends dim_eor_contracts to add custom dimensions, measures, parameters and sets. ;;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Minute" }
    allowed_value: { value: "Hour" }
    allowed_value: { value: "Date" }
    allowed_value: { value: "Day" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

  parameter: month_to_date {
    label: "Month to date - day number"
    type: string
    default_value: "Current Day - MTD"
    allowed_value: {value: "Current Day - MTD"}
    allowed_value: {value: "End of the month"}
    allowed_value: {value: "1"}
    allowed_value: {value: "2"}
    allowed_value: {value: "3"}
    allowed_value: {value: "4"}
    allowed_value: {value: "5"}
    allowed_value: {value: "6"}
    allowed_value: {value: "7"}
    allowed_value: {value: "8"}
    allowed_value: {value: "9"}
    allowed_value: {value: "10"}
    allowed_value: {value: "11"}
    allowed_value: {value: "12"}
    allowed_value: {value: "13"}
    allowed_value: {value: "14"}
    allowed_value: {value: "15"}
    allowed_value: {value: "16"}
    allowed_value: {value: "17"}
    allowed_value: {value: "18"}
    allowed_value: {value: "19"}
    allowed_value: {value: "20"}
    allowed_value: {value: "21"}
    allowed_value: {value: "22"}
    allowed_value: {value: "23"}
    allowed_value: {value: "24"}
    allowed_value: {value: "25"}
    allowed_value: {value: "26"}
    allowed_value: {value: "27"}
    allowed_value: {value: "28"}
    allowed_value: {value: "29"}
    allowed_value: {value: "30"}
    allowed_value: {value: "31"}
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      eor_contract_id,
      contract.admin_dash_link,
      employee_legal_name,
      employment_country,
      organization.company_name,
      contract.status,
      actual_start_date,
      end_date
    ]
  }

  set: detail_funnel {
    fields: [
      eor_contract_id,
      contract.admin_dash_link,
      employee_legal_name,
      employment_country,
      organization.company_name,
      contract.status,
      created_at_time,
      contract.client_signed_time,
      employee_contract.additional_information_reviewed_at_time,
      employee_contract.contractor_signed_time,
      employee_contract.client_signed_raw,
      actual_start_date,
      end_date
    ]
  }

  set: i9_detail {
    fields: [
      contract.contract_oid,
      contract.admin_dash_link,
      employee_legal_name,
      contractor.email,
      contractor.phone_number,
      employee_profile_id,
      eor.eor_type,
      organization.csm,
      organization.csm_email,
      organization.legal_company_name_clean,
      client.name,
      client.email,
      actual_start_date,
      i9_sections_1.status,
      i9_sections_2.status,
      i9_deadline,
      i9_days_left_before_deadline,
      i9_deadline_missed
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: i9_deadline_missed {
    group_label: "I9 dimensions - US only"
    type: yesno
    sql: iff(${i9_days_left_before_deadline} < 0, true, false) ;;
    html:
    {% if value == 'Yes' %}
      <div style="color: black; background-color: #e38b78; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
      <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %} ;;
  }


#}

#################
#--- MEASURES ---#
#################

#{


#}

}
