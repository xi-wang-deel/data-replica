view: cor_compliance_risks {
  sql_table_name:
   -- if dev -- dev_analytics.shield.cor_compliance_risks
   -- if prod -- analytics.shield.cor_compliance_risks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:04/03/25;;
## Updated date:04/03/25;;
## Description:'This view is for storing possible complaince risks that may arise for COR contracts.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_id {
    type: number
    group_label: "COR Contract Info"
    primary_key: yes
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables."
  }

  dimension: organization_id {
    type: number
    group_label: "COR Contract Info"
    sql: ${TABLE}.organization_id ;;
    description: "Related id to the organization table. Unique identifier of an organization."
  }

  dimension: worker_profile_id {
    type: number
    group_label: "COR Contract Info"
    sql: ${TABLE}.worker_profile_id ;;
    description: "This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
    For eor contracts, this shows the contractor_profile_id of the corresponding employee contract"
  }

  dimension: client_legal_entity_id {
    type: number
    group_label: "COR Contract Info"
    sql: ${TABLE}.client_legal_entity_id ;;
    description: "This is the legal entity id that the worker is doing the work for.
    Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: admin_dash_link {
    type: string
    group_label: "COR Contract Info"
    sql: ${TABLE}.admin_dash_link ;;
    description: "Link to the contract in admin dashboard/platform"
  }

  dimension: is_cor_lite {
    type: yesno
    group_label: "COR Contract Info"
    sql: ${TABLE}.is_cor_lite ;;
    description: "Flag to indicate if the agreement is assigned by Deel. Indicates if this is COR lite."
  }

  dimension: ic_is_premium_active {
    type: yesno
    group_label: "COR Contract Info"
    sql: ${TABLE}.ic_is_premium_active ;;
    description: "Boolean flag to identify if the contract has active premium at the moment. Only ic contracts can have premium."
  }

  dimension: is_active_now {
    type: yesno
    group_label: "COR Contract Info"
    sql: ${TABLE}.is_active_now ;;
    description: "Boolean showing whether the contract is currently active or not
    Activity rules:
    https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
  }

  dimension: contract_owning_legal_entity_country {
    type: string
    group_label: "COR Contract Info"
    sql: ${TABLE}.contract_owning_legal_entity_country ;;
    description: "Country of the legal entity that the contract is legally tied to.
    Shows the Deel Hiring LE for Shield (Deel INC) and EOR, shows the client hiring LE entity for other contract types."
  }

  dimension: client_legal_entity_country {
    type: string
    group_label: "COR Contract Info"
    sql: ${TABLE}.client_legal_entity_country ;;
    description: "Country of the legal entity that the worker is doing the work for.
    Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: worker_tax_residence_country {
    type: string
    group_label: "COR Contract Info"
    sql: ${TABLE}.worker_tax_residence_country ;;
    description: "Tax residency country of the worker. This can sometimes be different than contract_country for edge cases.
    Only 1 tax residency country is asked on platform."
  }

  dimension: job_title {
    type: string
    group_label: "COR Contract Info"
    sql: ${TABLE}.job_title ;;
    description: "Coalesce of job_title_name, job_title_clean and job_title_clean_grouped fields to get all possible job titles.     "
  }

  dimension: seniority_level {
    type: string
    group_label: "COR Contract Info"
    sql: ${TABLE}.seniority_level ;;
    description: "Job seniority level"
  }

  dimension: seniority_name {
    type: string
    group_label: "COR Contract Info"
    sql: ${TABLE}.seniority_name ;;
    description: "Seniority name"
}

dimension: industry {
type: string
  group_label: "COR Contract Info"
sql: ${TABLE}.industry ;;
description: "The industry the account's company is in"
}

dimension_group: activated_at {
  type: time
  group_label: "COR Contract Info"
  timeframes: [
    raw,
    time,
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}.activated_at ;;
  description: "Date when the contract got activated. Activity is defined by each product vertical for each contract type and can vary depending on the
  contract type concerned.
  Activity rules:
  https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
}

dimension_group: deactivated_at {
  type: time
  group_label: "COR Contract Info"
  timeframes: [
    raw,
    time,
    date,
    week,
    month,
    quarter,
    year
  ]
  sql: ${TABLE}.deactivated_at ;;
  description: "Date when the contract got deactivated. Deactivation is defined by each product vertical for each contract type and can vary depending on the
  contract type concerned.
  Activity rules:
  https://docs.google.com/document/d/1mpbK6u9DGTxqLHL5Np5Wyzbp0GZrdjKyjtzgfcCLrC8/edit?tab=t.0#heading=h.ynpcb2bo2bau"
}

  dimension: is_in_risk_category_1 {
    type: yesno
    group_label: "COR Compliance Risk Identifiers"
    sql: ${TABLE}.is_in_risk_category_1 ;;
    description: "This risk category is true if the contract has a COR eligibility assessment (record exists)"
  }

dimension: is_in_risk_category_2 {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.is_in_risk_category_2 ;;
  description: "This risk category is true if worker tax residency country is the same as client legal entity country"
}

dimension: is_in_risk_category_3 {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.is_in_risk_category_3 ;;
  description: "This risk category is true if any of below is true:
  1. Job title / Seniority level is one of Prohibited Seniorities (level 4 and above)
  2. Job title is one of Excluded Proffessions (eg. Doctor, laborer etc.)
  3. Organization Industry is one of Porhibited industries (eg. crypto, gambling etc.)"
}

dimension: is_in_risk_category_4 {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.is_in_risk_category_4 ;;
  description: "This risk category is true if worker tax residency country is in an extreme risk Country (eg. AF, CD)"
}

dimension: is_worker_in_us {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.is_worker_in_us ;;
  description: "True if the worker tax residency is in the US"
}

dimension: is_contract_older_than_one_year {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.is_contract_older_than_one_year ;;
  description: "True if contract is older than one year of length since activation."
}

dimension: is_tax_residency_equal_to_any_client_entity_country {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.is_tax_residency_equal_to_any_client_entity_country ;;
  description: "True if the worker tax residency country is the same as any of the client's legal entities. Client can have multiple entities."
}

dimension: has_fully_submitted_compliance_docs {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.has_fully_submitted_compliance_docs ;;
  description: "True if the worker that has submitted all necessary compliance docs for COR (there are 3 of them)."
}

dimension: has_client_le_with_local_payment {
  type: yesno
  group_label: "COR Compliance Risk Identifiers"
  sql: ${TABLE}.has_client_le_with_local_payment ;;
  description: "True if COR contract is on local collection. COR contracts associated with client legal entity which the local payment is enabled."
}

#}


#################
#--- MEASURES ---#
#################

#{

  measure: count_cor_contracts {
    type: count_distinct
    label: "Count COR Contracts"
    sql: ${contract_id} ;;
    description: "Total number of COR contracts"
  }

  measure: count_organizations {
    type: count_distinct
    label: "Count Organizations"
    sql: ${organization_id} ;;
    description: "Total number of Organizations that have/had cor contracts"
  }

  measure: count_client_legal_entities {
    type: count_distinct
    label: "Count Client Legal Entitie"
    sql: ${client_legal_entity_id} ;;
    description: "Total number of client legal entities that have/had cor contracts"
  }

  measure: count_cor_contracts_that_pass_all_risk_categories {
    type: count_distinct
    label: "Count COR Contracts that pass all risk categories"
    sql: ${contract_id} ;;
    description: "Total number of COR contracts that pass all risk categories."
    filters: [is_in_risk_category_1: "no", is_in_risk_category_2: "no", is_in_risk_category_3: "no", is_in_risk_category_4: "no"]
  }

  measure: count_cor_contracts_that_fail_one_plus_risk_categories {
    type: count_distinct
    label: "Count COR Contracts that fail 1+ risk categories"
    sql: CASE
          WHEN
            (CASE WHEN ${is_in_risk_category_1} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_2} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_3} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_4} THEN 1 ELSE 0 END)
          >= 1
          THEN${contract_id}
          ELSE NULL
          END ;;
    description: "Count COR Contracts that fail 1 or more risk categories"
  }

  measure: count_cor_contracts_that_fail_two_plus_risk_categories {
    type: count_distinct
    label: "Count COR Contracts that fail 2+ risk categories"
    sql: CASE
          WHEN
            (CASE WHEN ${is_in_risk_category_1} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_2} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_3} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_4} THEN 1 ELSE 0 END)
          >= 2
          THEN${contract_id}
          ELSE NULL
          END ;;
    description: "Count COR Contracts that fail 2 or more risk categories"
  }

  measure: count_cor_contracts_that_fail_three_plus_risk_categories {
    type: count_distinct
    label: "Count COR Contracts that fail 3+ risk categories"
    sql: CASE
    WHEN
            (CASE WHEN ${is_in_risk_category_1} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_2} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_3} THEN 1 ELSE 0 END) +
            (CASE WHEN ${is_in_risk_category_4} THEN 1 ELSE 0 END)
    >= 3
    THEN${contract_id}
    ELSE NULL
    END ;;
    description: "Count COR Contracts that fail 3 or more risk categories"
  }

  measure: count_cor_contracts_that_fail_all_risk_categories {
    type: count_distinct
    label: "Count COR Contracts that fail all risk categories"
    sql:${contract_id} ;;
    description: "Count COR Contracts that fail all 4 of the risk categories"
    filters: [is_in_risk_category_1: "yes", is_in_risk_category_2: "yes", is_in_risk_category_3: "yes", is_in_risk_category_4: "yes"]
  }

  measure: pct_cor_contracts_that_pass_all_risk_categories {
    type: number
    label: "% COR contracts that pass all risk categories"
    sql: ${count_cor_contracts_that_pass_all_risk_categories} / nullif(${count_cor_contracts}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of COR contracts that passes all risk categories"
  }

  measure: pct_cor_contracts_that_fail_all_risk_categories {
    type: number
    label: "% COR contracts that fail all risk categories"
    sql: ${count_cor_contracts_that_fail_all_risk_categories} / nullif(${count_cor_contracts}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of COR contracts that fails all risk categories"
  }

  measure: pct_cor_contracts_that_fail_one_plus_risk_categories {
    type: number
    label: "% COR contracts that fail 1+ risk categories"
    sql: ${count_cor_contracts_that_fail_one_plus_risk_categories} / nullif(${count_cor_contracts}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of COR contracts that 1 or more risk categories"
  }

  measure: pct_cor_contracts_that_fail_two_plus_risk_categories{
    type: number
    label: "% COR contracts that fail 2+ risk categories"
    sql: ${count_cor_contracts_that_fail_two_plus_risk_categories} / nullif(${count_cor_contracts}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of COR contracts that 2 or more risk categories"
  }

  measure: pct_cor_contracts_that_fail_three_plus_risk_categories {
    type: number
    label: "% COR contracts that fail 3+ risk categories"
    sql: ${count_cor_contracts_that_fail_three_plus_risk_categories} / nullif(${count_cor_contracts}, 0) ;;
    value_format_name: percent_1
    description: "Percentage of COR contracts that 3 or more risk categories"
  }


#}

}
