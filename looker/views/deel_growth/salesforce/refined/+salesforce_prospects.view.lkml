include: "../base/salesforce_prospects.view.lkml"

view: +salesforce_prospects {

  dimension: demo_srl {
    description: "Group of the SRL Reason to determine if it is a Demo or not"
    group_label: "Prospect Details"
    type: string
    sql:
    CASE
      WHEN LOWER(${mql_reason}) ILIKE '%demo%'
        OR LOWER(${mql_reason}) ILIKE '%sign up%' THEN 'Demo'
      WHEN ${mql_reason} IS NULL THEN NULL
      ELSE 'Non Demo'
    END ;;
  }

  dimension: prospect_type {
    description: "Classification of the prospect if it is a Lead or a Contact in Salesforce"
    group_label: "Prospect Details"
    type:  string
    sql:  case when ${contact_id} is null then 'Lead' else 'Contact' end ;;
  }

 }
