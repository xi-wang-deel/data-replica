view: rpt_onboarding_contract_attribution {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_onboarding.rpt_onboarding_contract_attribution
   -- if prod -- analytics.rpt_onboarding.rpt_onboarding_contract_attribution
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:09/30/25;;
## Updated date:09/30/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Related id to the organization table. Unique identifier of an organization."
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "This is the legal entity id that the worker is doing the work for.
    Always shows the client LE entity that the contract is associated with for all contract types."
  }

  dimension: attributed_opportunity_id {
    type: string
    sql: ${TABLE}.attributed_opportunity_id ;;
    description: "Success Plan ID attributed to the contract. In order for attribution to happen:
    * Core: The contract must not have 'rejected' Status; The contract must have a First Revenue Date; The contract and the opportunity must belong to the same Organization ID; The contract and the opportunity must match on Primary Product Code; The Contract Attribution Date must fall on / after the 1st day of the month before the opportunity's Line Item Start Date; In case there's more than 1 opportunity associated with the contract, the latest one (based on Line Item Start Date) prevails
    * Payroll: Attribution is done via success plan - by default, the opportunity associated with the success plan gets attributed to the contract."
  }

  dimension: attributed_success_plan_id {
    type: string
    sql: ${TABLE}.attributed_success_plan_id ;;
    description: "Success Plan ID attributed to the contract. In order for attribution to happen:
    * Core: The contract must not have 'rejected' Status; The contract must have a First Revenue Date; The contract and the success plan must belong to the same Organization ID; The contract and the success plan must match on Primary Product Code; The Contract Attribution Date must fall within the success plan's Attribution Window Beginning and Attribution Window End
    * Payroll: The contract and the success plan must belong to the same Organization ID; The contract and the success plan must match on Primary Product Code; The contract and the success plan must match on Legal Entity ID or Country; The Contract Attribution Date must fall on / before the success plan's Attribution Window End"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The product code of the primary product, as written in Salesforce's Product 2 object (e.g. EOR)"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.). This type includes all types of contracts (agreements, MSAs etc. as well) that exists in contract table."
  }

  dimension: attribution_strength {
    type: string
    sql: ${TABLE}.attribution_strength ;;
    description: "Strength of the opportunity attribution. This field is irrelevant for Payroll contract attribution - all records default to High Strength:
    * High Strength: Contract Attribution Date is on the month of the Line Item Start Date or the month prior
    * High Strength: Contract Attribution Date is within the 3 months after the month of the Line Item Start Date, and is still within the expected quantity associated with the opportunity's line item
    * Low Strength: Contract is attributed to the same opportunity as another prior contract for the same worker and product
    * Low Strength: Any other combination of contract / opportunity that does not fit within the conditions above"
  }

  dimension: is_strong_attribution {
    type: yesno
    sql: ${TABLE}.is_strong_attribution ;;
    description: "Flag indicating whether or not the attribution strength is high. This field is irrelevant for Payroll contract attribution - all records default to TRUE."
  }

  dimension: contract_attribution_date {
    type: date
    sql: ${TABLE}.contract_attribution_date ;;
    description: "Reference date of the contract, to be compared against the opportunity / success plan attribution window:
    * Core: Mininum date among Activated Date, Start Date, First Revenue Date and First Payment Date (any of these indicate that the contract is active)
    * Payroll: First Contract Cycle Date, falling back to First Revenue Date / Activated Date / Created Date (in this specific order)"
  }

#}

}
