################
#---ACCESS. ---#
################

access_grant: can_access_jira_risk_data {
  user_attribute: can_access_jira_risk_data
  allowed_values: [ "yes" ]
}



view: fact_jira_issues {
  sql_table_name:
    -- if dev -- dev_analytics.jira.fact_jira_issues
    -- if prod -- analytics.jira.fact_jira_issues
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
## Description:' Table stores all JIRA issues current details. Only Requested Projects are synced in Looker - If you need to sync a new project reach out through #deel-data. Deleted Issues are filtered out and wont be visible in this table. ';;

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: issue_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: parent_id {
    type: number
    hidden: yes
    sql: ${TABLE}.parent_id ;;
    description: "Parent ID for child issues."
  }

  dimension: epic_issue_id {
    type: string
    sql: ${TABLE}.epic_issue_id ;;
    description: "Service Desk:  Combination of Epic Issue ID + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."
  }

  dimension: top_epic_issue_id {
    type: string
    sql: ${TABLE}.top_epic_issue_id ;;
    description: "Service Desk:  Combination of Epic IDs + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: deel_user_profile_id {
    type: string
    sql: ${TABLE}.deel_user_profile_id ;;
    description: "Service Desk: Deel User Profile ID coming from vitally -
    label: Deel User Profile ID (Vitally) -
    Source: JIRA  -customfield_10645-
    Business Owner: ."

  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid;;
    description: "Service Desk: Contract OID -
    label: Contract OID -
    Source: JIRA  -customfield_10384-
    Business Owner: ."

  }

  dimension: ea_redlining_organization_id {
    type: string
    sql: ${TABLE}.ea_redlining_organization_id;;
    description: "Service Desk:  Custom Categorization for EA redlining organization_id -
    Source: JIRA  - Many -
    Business Owner: ."
  }

  dimension: ea_redlining_contract_oid {
    type: string
    sql: ${TABLE}.ea_redlining_contract_oid;;
    description: "Service Desk:  Custom Categorization for EA redlining contract_oid -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: issue_key {
    label: "Issue Key"
    type: string
    sql: ${TABLE}.issue_key  ;;
    description: "Issue key as display name inside JIRA UI."
  }

  dimension: issue_summary {
    type: string
    sql: ${TABLE}.issue_summary;;
    description: "Issue Summary description. Restricted for some sensitive projects"
  }

  dimension: issue_description {
    type: string
    sql: ${TABLE}.issue_description;;
    description: "Issue description describing the problem. Restricted for some sensitive projects"
  }

  dimension: risk_issue_summary {
      label: "Risk Summary - Restricted"
      group_label: "Risk Reporting"
      type: string
      sql: ${TABLE}.risk_issue_summary;;
      description: "Risk project Summary - Restricted field for Risk Team only. Business Owner: matthew.simko@deel.com"
      required_access_grants: [can_access_jira_risk_data]
    }

  dimension: risk_issue_description {
    label: "Risk Description - Restricted"
    group_label: "Risk Reporting"
    type: string
    sql: ${TABLE}.risk_issue_description;;
    description: "Risk project Description - Restricted field for Risk Team only
                  Business Owner: matthew.simko@deel.com"
    required_access_grants: [can_access_jira_risk_data]
  }

  dimension: resolution {
    label: "Resolution Comment"
    type: string
    sql: ${TABLE}.resolution ;;
    description: "Resolution type when closing the issue."
  }

  dimension: project_key {
    label: "Project Key"
    type: string
    sql: ${TABLE}.project_key ;;
    description: "JIRA Project Key Identifier"
  }

  dimension: project_name {
    type: string
    sql: ${TABLE}.project_name ;;
    description: "Project Name defined in JIRA."
  }

  dimension: project_category {
    label: "Project Category"
    type: string
    sql: ${TABLE}.project_category ;;
    description: "The name of the project category. Required on create, optional on update.."
  }

  dimension: assignee_name {
    group_label: "Assignee"
    type: string
    sql: ${TABLE}.assignee_name ;;
    description: "User Name assigned in JIRA."
  }

  dimension: is_assignee_account_deactivated {
    group_label: "Assignee"
    type: yesno
    sql: ${TABLE}.is_assignee_account_deactivated ;;
    description: "Flags if the users' account is active or inactive at the moment."
  }

  dimension: reporter_name {
    label: "Reporter"
    group_label: "Reporter"
    type: string
    sql: ${TABLE}.reporter_name ;;
    description: "User Name assigned in JIRA."
  }

  dimension: reporter_email {
    label: "Reporter Email"
    group_label: "Reporter"
    type: string
    sql: ${TABLE}.reporter_email ;;
    description: "The email address of the user. Depending on the user’s privacy setting, this may be returned as null."
  }

  dimension: is_reporter_account_deactivated {
    group_label: "Reporter"
    type: yesno
    sql: ${TABLE}.is_reporter_account_deactivated;;
    description: "Flags if the users' account is active or inactive at the moment."
  }

  dimension: reporter_groups {
    group_label: "Reporter"
    type: string
    sql: ${TABLE}.reporter_groups ;;
    description: "All Groups the user Belongs To"
  }

  dimension: creator_name {
    label: "Creator"
    group_label: "Creator"
    type: string
    sql: ${TABLE}.creator_name ;;
    description: "User Name that created the JIRA."
  }

  dimension: creator_email {
    label: "Creator Email"
    group_label: "Creator"
    type: string
    sql: ${TABLE}.creator_email ;;
    description: "The email address of the user that created the JIRA. Depending on the user’s privacy setting, this may be returned as null."
  }

  dimension: form_name {
    type: string
    sql: ${TABLE}.form_name ;;
    description: "'Form Type' or 'Request Type' filled in when creating the Request."
  }

  dimension: lead_name {
    group_label: "Team Lead"
    type: string
    sql: ${TABLE}.lead_name ;;
    description: "User Name assigned in JIRA."
  }

  dimension: is_user_group_dev {
    label: "Is DEV User Group"
    type: yesno
    sql: ${TABLE}.is_user_group_dev ;;
    description: "Indicates if user is in DEV user group."
  }

  dimension: priority {
    label: "Priority"
    type: string
    sql: ${TABLE}.priority ;;
    description: "Issue priority type. It can be Urgent, high, medium, low or no priority"
    group_label: "Priority dimensions"
  }

  dimension: priority_order {
    label: "Priority Order"
    type: string
    sql: ${TABLE}.priority_order ;;
    description: "Custom Numerical Order given to issue priority. 1) Urgent, 2) High, 3) Medium, 4) Low, 5) No priority"
    group_label: "Priority dimensions"
  }

  dimension: status_category {
    label: "Status Category"
    type: string
    sql: ${TABLE}.status_category ;;
    description: "The name of the status category. Categories are To Do, In Progress, Done."
  }

  dimension: status_name {
    type: string
    sql: ${TABLE}.status_name ;;
    description: "The name of the status. Status are created & defined in each project (i.e: Open, Escalated, Backlog, To Do, In Progress, Others.)"
  }

  dimension: issue_type {
    type: string
    sql: ${TABLE}.issue_type ;;
    description: "Issue type assigned to the issue. Issue Types are defined in each project (i.e: Task, Epic, Story, Bug, Others.)"
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}.created_date_category ;;
    description: "Custom category that classifies an issue by: Creation Date for the last 30days or 30 days +."
  }

  dimension: bug_discovered_on {
    type: string
    sql: ${TABLE}.bug_discovered_on;;
    description: "Service Desk: Bug Discovered On -
    label: Bug Discovered On: Indicates the environment where the bug was found -
    Source: JIRA  -customfield_10079 -
    Business Owner: ."

  }

  dimension: epic_name {
    label: "Epic Name"
    type: string
    sql: ${TABLE}.epic_name ;;
    description: "Service Desk:  Combination of Epic Issue Name + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: epic_key {
    label: "Epic Key"
    type: string
    sql: ${TABLE}.epic_key ;;
    description: "Service Desk:  Combination of Epic Issue Key + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: top_epic_name {
    label: "Top Epic Name"
    type: string
    sql: ${TABLE}.top_epic_name ;;
    description: "Service Desk:  Combination of Epic Names + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: top_epic_key {
    label: "Top Epic Key"
    type: string
    sql: ${TABLE}.top_epic_key ;;
    description: "Service Desk:  Combination of Epic Key + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: issue_category {
    type: string
    sql: ${TABLE}.issue_category;;
    description: "Service Desk: Issue Category -
    label: Issue Category -
    Source: JIRA  -customfield_10080-
    Business Owner: ."

  }

  dimension: ticket_size {
    label: "Size"
    type: string
    sql: ${TABLE}.ticket_size ;;
    description: "Service Desk: Ticket Size -
    label: Ticket Size -
    Source: JIRA  -customfield_10390 -
    Business Owner: ."

  }

  dimension: client_name_requester {
    type: string
    sql: ${TABLE}.client_name_requester  ;;
    description: "Service Desk: Client Name Requester -
    label: Client Name Requester -
    Source: JIRA  -customfield_10172 -
    Business Owner: ."
  }

  dimension: legal_request_type {
    type: string
    sql: ${TABLE}.legal_request_type  ;;
    description: "Service Desk: Legal Request Type -
    label: Legal Request Type -
    Source: JIRA  -customfield_10203 or  customfield_10412-
    Business Owner: ."
  }

  dimension: is_legal_local_franchise_registration_required {
    label: "Legal Corp - Local Franchise Registration Required"
    type: yesno
    sql: ${TABLE}.is_legal_local_franchise_registration_required  ;;
    description: "Service Desk: Legal Corp - Local Franchise Registration Required -
    Field: Legal Corp - Local Franchise Registration Required
    Source: JIRA  -customfield_15056-
    Business Owner: rikita.parbadia@deel.com"
  }

  dimension: is_legal_payroll_registration_required {
    label: "Legal Corp - Payroll Registration Required "
    type: yesno
    sql: ${TABLE}.is_legal_payroll_registration_required  ;;
    description: "Service Desk: Legal Corp - Payroll Registration Required -
    Field: Legal Corp - Payroll Registration Required
    Source: JIRA  -customfield_15057-
    Business Owner: rikita.parbadia@deel.com"
  }

  dimension: incorrectly_requested {
    label: "Incorrectly Requested - Which Team should have received it instead"
    type: string
    sql: ${TABLE}.incorrectly_requested ;;
    description: "Service Desk: When ticket is declined, indicates to which team should have been requested instead -
    label: Incorrectly Requested - Which Team should have received it instead -
    Source: JIRA  -customfield_10413-
    Business Owner: ."

  }

  dimension: corresponding_type_of_this_request {
    type: string
    sql: ${TABLE}.corresponding_type_of_this_request ;;
    description: "Service Desk: Type of Request defined in Issue -
    label: Corresponding Type of Request -
    Source: JIRA  -customfield_10411-
    Business Owner: ."

  }

  dimension: decline_reason {
    type: string
    sql: ${TABLE}.decline_reason ;;
    description: "Service Desk: Reason for Declining the Issue -
    label: Reason for Declining the Issue -
    Source: JIRA  -customfield_10403 or customfield_10405-
    Business Owner: ."

  }

  dimension: assigned_region_legal {
    label: "Region Legal"
    type: string
    sql: ${TABLE}.assigned_region_legal  ;;
    description: "Service Desk: Region assigned by Legal Team-
    label: Region Legal -
    Source: JIRA  -customfield_10316 -
    Business Owner: ."

  }

  dimension: contractor_email {
    type: string
    sql: ${TABLE}.contractor_email ;;
    description: "The email address of the user. Depending on the user’s privacy setting, this may be returned as null."
  }

  dimension: clients_email {
    type: string
    sql: ${TABLE}.clients_email ;;
    description: "Service Desk: Clients Email -
    label: Clients Email -
    Source: JIRA  -customfield_10198-
    Business Owner: ."
  }

  dimension: sla_starting_timer_category {
    label: "SLA Started at Category"
    type: string
    sql: ${TABLE}.sla_starting_timer_category ;;
    description: "Service Desk:  Defines categories to classify the starting point for Service Level Agreement (SLA). It consider as categories the events that have occurred within the past 30 days  or a separate category for events older than 30 days + -
    Source: JIRA  - coalesce(rs.last_reopening, ji.created_at) -
    Business Owner: ."
  }

  dimension: team_owning_the_request {
    type: string
    sql: ${TABLE}.team_owning_the_request ;;
    description: "Service Desk: Team Owner defined inside Issue -
    label: Team Owning the request -
    Source: JIRA  -customfield_10416-
    Business Owner: ."

  }


  dimension: oshd_tier {
    type: string
    sql: ${TABLE}.oshd_tier ;;
    description: "OSHD Service Desk: OSHD Tier -
    label: OSHD Tier -
    Source: JIRA  -customfield_11048 -
    Business Owner: ."

  }

  dimension: all_countries_multiselect {
    label: "All Countries Multiselect 1, 2 & 3 Combined"
    group_label: "All Countries Multiselect"
    type: string
    sql: ${TABLE}.all_countries_multiselect ;;
    description: "Service Desk: OSHD: All Countries Multiselect -
    label: All Countries Multiselect
    Source: JIRA  - 'customfield_10919', 'customfield_10920', 'customfield_15060' -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: all_countries_multiselect_1 {
    label: "All Countries Multiselect 1"
    group_label: "All Countries Multiselect"
    type: string
    sql: ${TABLE}.all_countries_multiselect_1 ;;
    description: "Service Desk: OSHD: All Countries Multiselect - 1 -
    label: All Countries Multiselect - 1
    Source: JIRA  - 'customfield_10919'' -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: all_countries_multiselect_2 {
    label: "All Countries Multiselect 2"
    group_label: "All Countries Multiselect"
    type: string
    sql: ${TABLE}.all_countries_multiselect_2 ;;
    description: "Service Desk: OSHD: All Countries Multiselect - 2 -
    label: All Countries Multiselect - 2
    Source: JIRA  - 'customfield_10920'' -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: all_countries_multiselect_3 {
    label: "All Countries Multiselect 3"
    group_label: "All Countries Multiselect"
    type: string
    sql: ${TABLE}.all_countries_multiselect_3 ;;
    description: "Service Desk: OSHD: All Countries Multiselect - 3 -
    label: All Countries Multiselect - 3
    Source: JIRA  - 'customfield_15060'' -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: all_states_multiselect_1 {
    label: "All States - Multiselect - 1 "
    type: string
    sql: ${TABLE}.all_states_multiselect_1 ;;
    description: "Service Desk: All States - Multiselect - 1
    label: All States - Multiselect - 1
    Source: JIRA  - 'customfield_15058' -
    Business Owner: rikita.parbadia@deel.com."
  }

  dimension: all_states_multiselect_2 {
    label: "All States - Multiselect - 2 "
    type: string
    sql: ${TABLE}.all_states_multiselect_2 ;;
    description: "Service Desk: All States - Multiselect - 2
    label: All States - Multiselect - 2
    Source: JIRA  - 'customfield_15059' -
    Business Owner: rikita.parbadia@deel.com."
  }

  dimension: embedded_payroll_root_cause {
    type: string
    sql: ${TABLE}.embedded_payroll_root_cause ;;
    description: "Service Desk: Embedded Payroll Root Cause -
    label: Embedded Payroll Root Cause
    Source: JIRA  - 'customfield_147230' -
    Business Owner: salome.schwarz@deel.com."
  }

  dimension: customfield_14730_employer_registration_of_a_client_entity {
    label: "Employer Registration of a Client Activity"
    type: string
    sql: ${TABLE}.customfield_14730_employer_registration_of_a_client_entity ;;
    description: "Service Desk: employer registration of a client entity -
    label: employer registration of a client entity
    Source: JIRA  - 'customfield_14730' -
    Business Owner: rikita.parbadia@deel.com."
  }

  dimension: customfield_18860_is_it_okr_related {
    label: "Is it OKR Related?"
    type: string
    sql: ${TABLE}.customfield_18860_is_it_okr_related ;;
    description: "Service Desk: PHRIS -
    label: Is it OKR Related?
    Source: JIRA  - 'customfield_18860' -
    Business Owner: vitoria.varea@deel.com."
  }

  dimension: customfield_11224_customer_type {
    label: "Customer Type"
    type: string
    sql: ${TABLE}.customfield_11224_customer_type ;;
    description: "KSD Service Desk: Customer Type-
    label: Customer Type
    Source: JIRA  - 'customfield_11224' -
    Business Owner: adam.klass@deel.com."
  }

  dimension: customfield_11219_mass_comm_reason {
    label: "Mass Comm Reasons"
    type: string
    sql: ${TABLE}.customfield_11219_mass_comm_reason ;;
    description: "KSD Service Desk: For which reason does this request qualify for a mass communication?-
    label: Mass Comm Reasons
    Source: JIRA  - 'customfield_11224' -
    Business Owner: adam.klass@deel.com."
  }

  dimension: customfield_19455_is_compliance_update_related {
    label: "Is Compliance Update Related?"
    type: yesno
    sql: ${TABLE}.customfield_19455_is_compliance_update_related ;;
    description: "KSD Service Desk: Is Compliance Update Related? -
    label: Is Compliance Update Related?
    Source: JIRA  - 'customfield_19455' -
    Business Owner: adam.klass@deel.com."
  }

  dimension: oshd_level {
    label: "OSHD Level"
    type: string
    sql: ${TABLE}.oshd_level ;;
    description: "OSHD SD: Indicates the Level of the OSHD request. -
    label: OSHD Level
    Source: JIRA customfield_14152 -
    Business Owner: deniz.kilinc@deel.com."
  }

  dimension: oshd_subcategory {
    label: "Subcategory"
    type: string
    sql: ${TABLE}.oshd_subcategory ;;
    description: "Indicates the type of request from OSHD subcategory customfield."
  }

  dimension: oshd_gap_type {
    type: string
    sql: ${TABLE}.oshd_gap_type ;;
    description: "Service Desk: Indicates the type of gap - product, ops, knowledge or none that keeps agent from resolving the ticket -
    label: OSHD Gap Type -
    Source: JIRA  -customfield_10411-
    Business Owner: ."
    }

  dimension: oshd_is_bug {
    type: string
    sql: ${TABLE}.oshd_is_bug ;;
    description: "Service Desk: Field in OSHD to determine if issue is a Bug -
    label: OSHD is Bug? -
    Source: JIRA  -customfield_10437-
    Business Owner: ."

  }

  dimension: oshd_zendesk_root_cause {
    type: string
    sql: ${TABLE}.oshd_zendesk_root_cause ;;
    description: "Service Desk: OSHD -
    Field: Zendesk Root Cause
    Source: JIRA  -customfield_12435-
    Business Owner: ivan.ivanko@deel.com"

  }

  dimension: cohd_region {
    type: string
    sql: ${TABLE}.cohd_region ;;
    description: "Service Desk: COHD -
    Field: Region
    Source: JIRA  -customfield_13734-
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_12636_reason_for_rejection {
    label: "Reason for Rejection"
    type: string
    sql: ${TABLE}.customfield_12636_reason_for_rejection ;;
    description: "Service Desk: Reason for Rejection -
    Field: Reason for Rejection
    Source: JIRA  -customfield_12636-
    Business Owner: jaime.trope@deel.com"
  }

  dimension: is_msa_negotiated_in_ms_word_required {
    type: yesno
    label: "Is MSA required to be negotiated using MS Word?"
    sql: ${TABLE}.is_msa_negotiated_in_ms_word_required ;;
    description: "Service Desk: Boolean to indicate whether the MSA needs to be negotiated using MS Word -
    label: Do you require the MSA to be negotiated using MS Word? -
    Source: JIRA  -customfield_14405 -
    Business Owner: mark.barber@deel.com."
  }

  dimension: first_status_update {
    type: string
    sql: ${TABLE}.first_status_update ;;
    description: "Service Desk:  First Status Update -
    Source: JIRA  -First Status update in int_jira_deel_changelogs -
    Business Owner: ."
  }

  dimension: first_status_updated_by_user {
    type: string
    sql: ${TABLE}.first_status_updated_by_user ;;
    description: "Service Desk:  User who selected the first Status -
    Source: JIRA  -User who selected the first Status in int_jira_deel_changelogs -
    Business Owner: ."

  }

  dimension: last_status_updated_by_user {
    label: "Last Status Updated by"
    type: string
    sql: ${TABLE}.last_status_updated_by_user ;;
    description: "Service Desk:  User who selected the last Status -
    Source: JIRA  -User who selected the last Status in int_jira_deel_changelogs -
    Business Owner: ."

  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}.employment_country ;;
    description: "Service Desk: Employment Country -
    label: Employment Country -
    Source: JIRA  -customfield_10494 or customfield_10808-
    Business Owner: ."

  }

  dimension: oshd_country {
    label: "Ops SD Country"
    type: string
    sql: ${TABLE}.oshd_country ;;
    description: "Service Desk: Merged Country field for all OPS SD (COHD, OSHD) -
    label: OPS SD Country -
    Source: JIRA  -customfield_10167-
    Business Owner: ."
  }

  dimension: customer_size {
    type: string
    sql: ${TABLE}.customer_size ;;
    description: "Service Desk: Customer Size -
    label: Customer Size -
    Source: JIRA  -customfield_11306-
    Business Owner: ."

  }

  dimension: high_value {
    type: string
    sql: ${TABLE}.high_value ;;
    description: "Service Desk:  Value of the Issue: Internal or External -
    Source: JIRA  -High Value field -
    Business Owner: ."

  }

  dimension: admin_link_to_the_profile {
    type: string
    sql: ${TABLE}.admin_link_to_the_profile ;;
    description: "Service Desk: Admin Link to the profile ID -
    label: Admin Link to the profile ID -
    Source: JIRA  -customfield_10645-
    Business Owner: ."
    link: {
      label: "Go to admin"
      url: "{{ value }}"
    }

  }

  dimension: oshd_request_type2 {
    label: "OSHD Request Type"
    type: string
    sql: ${TABLE}.oshd_request_type2 ;;
    description: "Service Desk: Indicates the request type of Jira ticket. -
    label: OSHD Request Type -
    Source: JIRA  -customfield_10010-
    Business Owner: ."
  }

  dimension: withdrawal_provider {
    type: string
    sql: ${TABLE}.withdrawal_provider ;;
    description: "Service Desk: Withdrawal Provider -
    label: Withdrawal Provider -
    Source: JIRA  -customfield_10459-
    Business Owner: ."

  }

  dimension: withdrawal_currency {
    type: string
    sql: ${TABLE}.withdrawal_currency ;;
    description: "Service Desk: Withdrawal Currency. -
    label: Withdrawal Currency -
    Source: JIRA  -customfield_10685-
    Business Owner: ."

  }

  dimension: eor_main_category {
    type: string
    sql: ${TABLE}.eor_main_category ;;
    description: "Service Desk: EOR Main Category. -
    label: EOR Main Category -
    Source: JIRA  -customfield_10627-
    Business Owner: ."
  }

  dimension: what_is_lacking_escalation_reason {
    type: string
    sql: ${TABLE}.what_is_lacking_escalation_reason ;;
    description: "Service Desk: What is Lacking Escalation Reason. -
    label: What is Lacking Escalation Reason -
    Source: JIRA  -customfield_10702-
    Business Owner: ."

  }

  dimension: what_is_lacking_author_name {
    type: string
    sql: ${TABLE}.what_is_lacking_author_name ;;
    description: "Service Desk: User Completing the field What is Lacking Escalation Reason. -
    label: What is Lacking Author Name -
    Source: JIRA  -customfield_10702-
    Business Owner: ."

  }

  dimension: what_type_of_access_is_required {
    type: string
    sql: ${TABLE}.what_type_of_access_is_required ;;
    description: "Service Desk: What Type of Access is Required. -
    label: What Type of Access is Required -
    Source: JIRA  -customfield_10736-
    Business Owner: ."

  }

  dimension: what_type_of_access_is_required_author_name {
    type: string
    sql: ${TABLE}.what_type_of_access_is_required_author_name ;;
    description: "Service Desk: User that Completed the field What Type of Access is Required. -
    label: What Type of Access is Required Author Name -
    Source: JIRA  -customfield_10736-
    Business Owner: ."

  }

  dimension: reasons_for_handover {
    type: string
    sql: ${TABLE}.reasons_for_handover ;;
    description: "Service Desk: Reasons for Handover -
    label: Reasons for Handover -
    Source: JIRA  -customfield_10910-
    Business Owner: ."


  }

  dimension: reasons_for_handover_author_name {
    type: string
    sql: ${TABLE}.reasons_for_handover_author_name ;;
    description: "Service Desk: Reasons for Handover Author Name -
    label: Reasons for Handover Author Name-
    Source: JIRA  -customfield_10910-
    Business Owner: ."

  }

  dimension: contractor_name {
    type: string
    sql: ${TABLE}.contractor_name ;;
    description: "Service Desk: Contractor Name -
    label: Contractor Name -
    Source: JIRA  -customfield_10213-
    Business Owner: ."

  }

  dimension: product_line_assignment {
    type: string
    sql: ${TABLE}.product_line_assignment;;
    description: "Service Desk: Product Line Assignement -
    label: Product Line Assignement  -
    Source: JIRA  -customfield_10410-
    Business Owner: ."


  }

  dimension: was_this_false_alarm {
    type: string
    sql: ${TABLE}.was_this_false_alarm;;
    description: "Service Desk: True is it was a false alarm -
    label: Was this a False Alarm?  -
    Source: JIRA  -customfield_10835-
    Business Owner: ."

  }

  dimension: zd_escalator {
    type: string
    sql: ${TABLE}.zd_escalator;;
    description: "Service Desk: User who Escalated Zendesk Ticket -
    label: Zendesk Ticket Escalator Name -
    Source: JIRA  -customfield_10879-
    Business Owner: ."

  }

  dimension: zd_escalator_team {
    type: string
    sql: ${TABLE}.zd_escalator_team;;
    description: "Service Desk: Team of the User who Escalated Zendesk Ticket -
    label: Zendesk Ticket Escalator Team -
    Source: JIRA  -customfield_10879-
    Business Owner: ."

  }

  dimension: zd_escalator_pod {
    type: string
    sql: ${TABLE}.zd_escalator_pod;;
    description: "Service Desk: POD of the User who Escalated Zendesk Ticket -
    label: Zendesk Ticket Escalator POD -
    Source: JIRA  -customfield_10879-
    Business Owner: ."

  }

  dimension: zd_escalator_age {
    type: string
    sql: ${TABLE}.zd_escalator_age;;
    description: "Service Desk: Deel Age of the User who Escalated Zendesk Ticket -
    label: Zendesk Ticket Escalator Deel Age -
    Source: JIRA  -customfield_10879-
    Business Owner: ."
  }

  dimension: all_countries {
    type: string
    sql: ${TABLE}.all_countries;;
    description: "Service Desk: All Countries Multiselect -
    label: All Countries -
    Source: JIRA  -customfield_10808 -
    Business Owner: Mateus Meneghini."

  }

  dimension: ea_redlines {
    type: string
    sql: ${TABLE}.ea_redlines;;
    description: "Service Desk: EA Redlines -
    label: EA Redlines -
    Source: JIRA  -customfield_11154 -
    Business Owner: ."

  }

  dimension: redlining_type {
    type: string
    sql: ${TABLE}.redlining_type;;
    description: "Service Desk:  Custom Categorization for Redlining Type -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: manual_redlines_ea_change_required {
    type: string
    sql: ${TABLE}.manual_redlines_ea_change_required ;;
    description: "Service Desk: Manual Redlines EA Change Required -
    label: Manual Redlines EA Change Required -
    Source: JIRA  -customfield_12411 -
    Business Owner: ."

  }

  dimension: off_platform_redlining_level {
    type: string
    sql: ${TABLE}.off_platform_redlining_level ;;
    description: "Service Desk:  Custom Hardcoded Field to indicate Redliling level (1 - Manual redline request, 2 - EA change required, 3 - Escalated to HRX) -
    Source: JIRA  - Many -
    Business Owner: ."
  }

  dimension: l2_and_l3_main_or_sub_category {
    label: "Main Category"
    type: string
    sql: ${TABLE}.l2_and_l3_main_or_sub_category ;;
    description: "Earliest Active SubCategory field inserted within ('customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675', 'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611', 'customfield_13770', 'customfield_15090')"
  }

  dimension: admin_contract_link {
    type: string
    sql: ${TABLE}.admin_contract_link;;
    description: "Service Desk: Admin Contract Link -
    label: Admin Contract Link -
    Source: JIRA  -customfield_10678-
    Business Owner: ."

  }

  dimension: issue_domain {
    type: string
    sql: ${TABLE}.issue_domain;;
    description: " Issue Domain - Inherited from Zendesk escalated Ticket or Manual Input"
  }

  dimension: customer_tier {
    type: string
    sql: ${TABLE}.customer_tier;;
    description: "Service Desk: Customer Tier -
    label: Customer Tier -
    Source: JIRA  -customfield_11253-
    Business Owner: ."

  }

  dimension: onhold_on_other_team {
    label: "On Hold on Other Team"
    type: string
    sql: ${TABLE}.onhold_on_other_team ;;
    description: "Service Desk: On Hold on Other team -
    label: On Hold on Other team -
    Source: JIRA  -customfield_11025-
    Business Owner: ."

  }

  dimension: customfield_10768_google_doc_link {
    group_label: "SOP"
    label: "URL to Google Documents"
    type: string
    sql: ${TABLE}.customfield_10768_google_doc_link ;;
    description: "SOP Project: Please provide URL to Google Documents where you have the draft copy -
    label: Please provide URL to Google Documents where you have the draft copy -
    Source: JIRA  -customfield_10768 -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: customfield_14047_opendeel_article {
    group_label: "SOP"
    label: "OpenDeel Article"
    type: string
    sql: ${TABLE}.customfield_14047_opendeel_article ;;
    description: "SOP Project: OpenDeel Article-
    label: OpenDeel Article -
    Source: JIRA  -customfield_14047 -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: customfield_14521_sop_tier {
    group_label: "SOP"
    label: "SOP Tier"
    type: string
    sql: ${TABLE}.customfield_14521_sop_tier ;;
    description: "SOP Project: SOP Tier -
    label: SOP Tier -
    Source: JIRA  -customfield_14521 -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: customfield_14534_sop_team_lead {
    group_label: "SOP"
    label: "SOP Team Lead"
    type: string
    sql: ${TABLE}.customfield_14534_sop_team_lead ;;
    description: "SOP Project: SOP Team Lead -
    label: SOP Team Lead -
    Source: JIRA  -customfield_14534 -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: customfield_14542_sop_central_qa_poc {
    group_label: "SOP"
    label: "SOP Central QA POC"
    type: string
    sql: ${TABLE}.customfield_14542_sop_central_qa_poc ;;
    description: "SOP Project: SOP Central QA POC
    label: SOP Central QA POC -
    Source: JIRA  -customfield_14542 -
    Business Owner: jaafar.altell@deel.com."
  }

  dimension: customfield_15989_l3_assignee {
    label: "L3 Assignee"
    type: string
    sql: ${TABLE}.customfield_15989_l3_assignee ;;
    description: "OSHD Project: L3 Assignee
    label: L3 Assignee -
    Source: JIRA  -customfield_15989 -
    Business Owner: efosa.emuze@deel.com."
  }

  dimension: customfield_21993_l3_decline_reason {
    label: "L3 Decline Reason"
    type: string
    sql: ${TABLE}.customfield_21993_l3_decline_reason ;;
    description: "OSHD Project: L3 Decline Reason
    label: L3 Assignee -
    Source: JIRA  -customfield_21993 -
    Business Owner: efosa.emuze@deel.com."
  }

  dimension: customfield_21994_l3_resolution_reason {
    label: "L3 Resolution Reason"
    type: string
    sql: ${TABLE}.customfield_21994_l3_resolution_reason ;;
    description: "OSHD Project: L3 Resolution Reason
    label: L3 Assignee -
    Source: JIRA  -customfield_21994 -
    Business Owner: efosa.emuze@deel.com."
  }

  dimension: customfield_10089_satisfaction_rating {
    label: "Satisfaction (CSAT) Score"
    group_label: "Satisfaction (CSAT)"
    type: number
    sql: ${TABLE}.customfield_10089_satisfaction_rating ;;
    description: "OSHD Project: Satisfaction (CSAT)
    label: Satisfaction (CSAT) -
    Source: JIRA  -customfield_10089 -
    Business Owner: juraj.podgajski@deel.com."
  }

  dimension_group: customfield_10090_satisfaction_rating_date {
    label: "Satisfaction (CSAT) Submitted"
    group_label: "Satisfaction (CSAT)"
    type: time
    timeframes: [
      time,
      hour,
      hour_of_day,
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.customfield_10090_satisfaction_rating_date ;;
    description: "OSHD Project: Satisfaction (CSAT) Submitted
    label: Satisfaction (CSAT) Submitted -
    Source: JIRA  -customfield_10090 -
    Business Owner: juraj.podgajski@deel.com."
  }

  dimension: customfield_17406_offboarding_stage {
    label: "Offboarding Stage"
    type: string
    sql: ${TABLE}.customfield_17406_offboarding_stage ;;
    description: "OSHD Project: Offboarding Stage
    label: Offboarding Stage -
    Source: JIRA  -customfield_17406 -
    Business Owner: rafaela.tord@deel.com."

  }

  dimension: customfield_10407_reason_of_escalation {
    label: "Reason of Escacalation"
    type: string
    sql: ${TABLE}.customfield_10407_reason_of_escalation ;;
    description: "OSHD Project: Reason for Offboarding
    label: Reason for Offboarding -
    Source: JIRA  -customfield_17407 -
    Business Owner: rafaela.tord@deel.com."

  }

  dimension: customfield_17407_reason_for_offboarding {
    label: "Reason For Offboarding"
    type: string
    sql: ${TABLE}.customfield_17407_reason_for_offboarding ;;
    description: "OSHD Project: Reason for Offboarding
    label: Reason for Offboarding -
    Source: JIRA  -customfield_17407 -
    Business Owner: rafaela.tord@deel.com."

  }

  dimension: customfield_23353_termination_path {
    label: "Termination Path "
    type: string
    sql: ${TABLE}.customfield_23353_termination_path ;;
    description: "COHD Project: Termination Path
    label: Termination Path -
    Source: JIRA  -customfield_23353 -
    Business Owner: kristina.fomina@deel.com."

  }

  dimension: customfield_14642_new_entity_id {
    label: "New Entity ID"
    type: number
    sql: ${TABLE}.customfield_14642_new_entity_id ;;
    description: "OSHD Project: New Entity ID
    label: New Entity ID -
    Source: JIRA  -customfield_14642 -
    Business Owner: rafaela.tord@deel.com."
  }

  dimension: sop_team {
    label: "Team"
    type: string
    sql: ${TABLE}.sop_team ;;
    description: "Service Desk: SOP Team -
    label: SOP Team -
    Source: JIRA  -customfield_12657 -
    Business Owner: ."

  }

  dimension: sop_escalate_to {
    label: "Escalate To"
    type: string
    sql: ${TABLE}.sop_escalate_to ;;
    description: "Service Desk: SOP Escalate To -
    label: SOP Escalate To -
    Source: JIRA  -customfield_12656 -
    Business Owner: ."

  }

  dimension: is_this_for_eor_or_gp {
    type: string
    sql: ${TABLE}.is_this_for_eor_or_gp;;
    description: "OSHD Service Desk: Is this for EOR or GP? Output: null, gp or eor-
    label: OSHD Is this for EOR or GP? -
    Source: JIRA  -customfield_12469 -
    Business Owner: ."
  }




  dimension_group: created_at{
    type: time
    group_label: "Created At"
    timeframes: [
      raw,
      time,
      hour,
      hour_of_day,
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}.created_at ;;
    description: "This dimension represents the timestamp when an issue was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends over time."
  }

dimension_group: sla_starting_timer{
  type: time
  group_label: "SLA Started At"
  timeframes: [
    raw,
    time,
    hour,
    hour_of_day,
    date,
    week,
    month,
    quarter,
    year
  ]
  #convert_tz: no
  #datatype: date
  sql: ${TABLE}.sla_starting_timer ;;
  description: "Timestamp when the SLA (Service Level Agreement) calculation for an issue started. The field considers the issue creation or latest reopening as the SLA starting timestamp. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue sla starting time over different time intervals and identifying any patterns or trends over time."
}


 dimension_group: first_response_time{
   type: time
   group_label: "First Response at"
   timeframes: [
     raw,
     time,
     date,
     week,
     month,
     quarter,
     year
   ]
   #convert_tz: no
   #datatype: date
   sql: ${TABLE}.first_response_time ;;
   description: "Service Desk:  1st Comment after SLA_start_timer field started -
    Source: JIRA  - 1st Comment after coalesce(rs.last_reopening, ji.created_at) -
    Business Owner: ."
 }

  dimension_group: first_assigned_at {
    group_label: "First Assigned At"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}.first_assigned_at ;;
    description: "Service Desk: First event where field_id = 'Assignee' -
    Source: JIRA  -assignee field first update from issue_field_history_fields -
    Business Owner: ."
  }

  dimension_group: resolved_at{
    type: time
    group_label: "Resolved at"
    timeframes: [
      raw,
      time,
      hour,
      hour_of_day,
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}.resolved_at ;;
    description: "Issue Resolution Timestamp"
  }

    dimension_group: due_date{
    type: time
    label: "0 - Due Date"
    group_label: "Due Date"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}.due_date ;;
    description: "Issue Due Date Timestamp"
  }

  dimension_group: customfield_15120_original_due_date{
    type: time
    label: "1 - Original Due Date"
    group_label: "Due Date"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}.customfield_15120_original_due_date ;;
    description: "Issue Original Due Date Timestamp
    RSD Service Desk: Original Due Date -
    label: Original Due Date -
    Source: JIRA  - customfield_15120 -
    Business Owner: susan.mbogo@deel.com"
  }


  dimension_group: was_escalated_at{
    label: "Escalated At"
    group_label: "Escalations"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.was_escalated_at ;;
    description: "Escalation timestamp"
  }

  dimension_group: epic_child_earliest_start_date{
    group_label: "Epic Child Start"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.epic_child_earliest_start_date ;;
    description: "Service Desk:  Minimum Start Date in Child Issues for Parent Epic -
    Source: JIRA  - minimum time a child issue from the epic started  -
    Business Owner: ."
  }

  dimension_group: epic_child_latest_end_date{
    group_label: "Epic Child Latest End"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.epic_child_latest_end_date ;;
    description: "Service Desk:  Maximum End Date in Child Issues for Parent Epic -
    Source: JIRA  - maximum time a child issue from the epic was closed -
    Business Owner: ."
  }

  dimension_group: first_sprint_added_time{
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_sprint_added_time ;;
    description: "Timestamp for The first time an issue was added to a sprint"
  }

  dimension: story_points {
    type: number
    sql: ${TABLE}.story_points ;;
    description: "Service Desk: Issue Story Points -
    label: Issue Story Points -
    Source: JIRA  -customfield_10026-
    Business Owner: ."
  }

  dimension: times_reopened {
    type: number
    sql: ${TABLE}.times_reopened ;;
    description: "Service Desk:  Indicates the number of times an Issue was  in Status Reopened -
    Source: JIRA  -int_jira_deel_changelogs_fields -
    Business Owner: ."
  }

  dimension: hours_to_resolution {
    label: "Hs to Resolution"
    type: number
    sql: ${TABLE}.hours_to_resolution ;;
    description: "Custom calculation for resolved issues: hours between creation until resolved."
  }

  dimension: days_open {
    type: number
    sql: ${TABLE}.days_open  ;;
    description: "Custom calculation for unresolved issues: days between creation until now."
  }

  dimension: ops_service_help_desk_subgroup {
    label: "OPS SD SubCategory"
    type: string
    sql: ${TABLE}.ops_service_help_desk_subgroup ;;
  description: "Categorized based on Issue Type"
  }

dimension: number_of_total_assignees {
  type: number
  sql: ${TABLE}.number_of_total_assignees ;;
  description: "Total number of assignments for the issue, counting all assignee changes (including repeated assignments to the same person)."
  link: {
    label: "View Assignee History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Assignee&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

dimension: number_of_total_escalated_to {
  label: "Number of Total 'Escalated to'"
  type: number
  sql: ${TABLE}.number_of_total_escalated_to ;;
  description: "Total number of times the issue was escalated, counting all changes (including repeated escalations to the same team)."
  link: {
    label: "View Escalated To History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Escalate%20to&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

dimension: number_of_distinct_assignees {
  type: number
  sql: ${TABLE}.number_of_distinct_assignees ;;
  description: "Total number of unique users that have been assigned to the issue."
  link: {
    label: "View Assignee History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Assignee&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

dimension: number_of_distinct_escalated_to {
  label: "Number of distinct 'Escalated to'"
  type: number
  sql: ${TABLE}.number_of_distinct_escalated_to ;;
  description: "Total number of unique teams to which the issue has been escalated."
  link: {
    label: "View Escalated To History"
    url: "https://deel.cloud.looker.com/explore/jira/fact_jira_issues?fields=fact_jira_issues.jira_issue_link,issues_events_history.event_category,issues_events_history.event_started_at_time,issues_events_history.event_starting_value_name&f[issues_events_history.event_category]=Escalate%20to&f[fact_jira_issues.jira_issue_link]={{ jira_issue_link._value }}&sorts=issues_events_history.event_started_at_time+asc"
  }
}

  dimension: number_of_comments {
    type: number
    sql: ${TABLE}.number_of_comments  ;;
    description: "Service Desk:  Count Comments after SLA_start_timer field started -
    Source: JIRA  - Count Comments after coalesce(rs.last_reopening, ji.created_at) -
    Business Owner: ."
  }

  dimension: oshd_number_of_escalated_tickets {
    type: number
    sql: ${TABLE}.oshd_number_of_escalated_tickets  ;;
    description: "Custom logic to calculate if an OSHD subtaks escalated(escalated from another team). Number of tickets that has been escalated to other teams"
  }

  dimension: oshd_duration_min_of_escalated_tickets {
    type: number
    sql: ${TABLE}.oshd_duration_min_of_escalated_tickets  ;;
    description: "Custom logic to calculate the handling duration an OSHD subtaks escalated(escalated from another team).How much time did it take to resolve escalated issues (in minutes)?"
  }

  dimension_group: last_comment_date {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}.last_comment_date ;;
    description: "Last Comment Timestamp"
  }

  dimension_group: last_field_update_date {
    label: "Last Status Update At"
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}.last_field_update_date ;;
    description: "Last Field Update Timestamp"
  }

  dimension: fintech_and_connectivity_team {
    type: string
    sql: ${TABLE}.fintech_and_connectivity_team;;
    description: "Fintech & Connectivity Teams"
  }

  dimension: fintech_and_connectivity_oshd_tier {
    type: string
    sql: ${TABLE}.fintech_and_connectivity_oshd_tier;;
    description: "Fintech & Connectivity OSHD Tier"
  }

  dimension: assignees {
    type: string
    sql: ${TABLE}.assignees ;;
    description: "Array containing all ever users assigned to the issue at any point in time"
  }

  dimension: legal_entity_name {
    type: string
    sql: ${TABLE}.legal_entity_name ;;
    description: "The name of entity"
  }

  dimension_group: first_status_update_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week
    ]
    sql: ${TABLE}.first_status_update_at ;;
    description: "Service Desk:  First Status Update Timestamp -
    Source: JIRA  -First Status update timestamps in int_jira_deel_changelogs -
    Business Owner: ."
  }


  dimension: does_the_fix_require_deployment {
    type: string
    sql: ${TABLE}.does_the_fix_require_deployment ;;
  description: "OSHD Service Desk: Does this Fix the required deployment -
  label: Does this Fix the required deployment -
  Source: JIRA  -customfield_11226 -
  Business Owner: ."
  }

  dimension: label_was_escalated_to_engineering {
    label: "Was Escalated to Engineering"
    type: yesno
    sql: ${TABLE}.label_was_escalated_to_engineering;;
    description: "Service Desk:  Yes if is escalated-engineering inside JIRA (Issue has tag escalated-engineering) -
    Source: JIRA  - label escalated-engineering in issue_multiselect_history -
    Business Owner: ."
  }

  dimension: label_was_escalated_to_fintechops {
    label: "Was Escalated to Fintechops"
    type: yesno
    sql: ${TABLE}.label_was_escalated_to_fintechops;;
    description: "Service Desk:  Yes if is escalated-fintech-ops inside JIRA (Issue has tag escalated-fintech-ops) -
    Source: JIRA  - label escalated-fintech-ops in issue_multiselect_history -
    Business Owner: ."
  }

  dimension: label_was_escalated_to_techops {
    label: "Was Escalated to Techops"
    type: yesno
    sql: ${TABLE}.label_was_escalated_to_techops;;
    description: "Service Desk:  Yes if is escalated-tech-ops inside JIRA (Issue has tag escalated-tech-ops) -
    Source: JIRA  - label escalated-tech-ops in issue_multiselect_history -
    Business Owner: ."
  }

  dimension: label_was_reopened {
    label: "Was Reopened"
    type: yesno
    sql: ${TABLE}.label_was_reopened;;
    description: "Service Desk:  Yes if is Reopened inside JIRA (Issue has tag Reopened) -
    Source: JIRA  - label reopened in issue_multiselect_history -
    Business Owner: ."
  }

  dimension: is_oshd_related_to_gp_onboarding_hris {
    label: "Is it related to GP Onboarding Integration (HRIS)?"
    type: yesno
    sql: ${TABLE}.is_oshd_related_to_gp_onboarding_hris = 'Yes';;
    description: "Service Desk: Value inserted in OSHD form to flag issues related to GP Onboarding -
    label: Is this request related to GP Onboarding Integration (HRIS)? -
    Source: JIRA  -customfield_13819-
    Business Owner: ."
  }

  dimension: is_oshd_request_related_to_zd_ticket {
    label: "Is this request related to Zendesk ticket?"
    type: yesno
    sql: ${TABLE}.is_oshd_request_related_to_zd_ticket = 'Yes';;
    description: "Service Desk: Value inserted in OSHD form to flag issues related to a Zendesk Ticket -
    label: Is this request related to Zendesk ticket? -
    Source: JIRA  -customfield_10429-
    Business Owner: ."
  }

  dimension: oshd_select_type_of_ticket {
    label: "Select type of ticket:(Bug or Product Request)"
    type: string
    sql: ${TABLE}.oshd_select_type_of_ticket;;
    description: "Service Desk: Select Ticket Type: Bug or Product Request -
                  label: Please select type of ticket -
                  Source: JIRA  -customfield_13923-
                  Business Owner: Eugene Shulitskyi."
  }

  dimension: issue_urgency {
    label: "Urgency"
    type: string
    sql: ${TABLE}.issue_urgency;;
    description: "Service Desk: GPKTLO  -
                  label: Time tracking
                  Source: JIRA  -customfield_14193-
                  Business Owner: louis.tissot@deel.com."
  }

  dimension: customfield_14963_sentry_project_type {
    label: "Project Type"
    group_label: "Sentry"
    type: string
    sql: ${TABLE}.customfield_14963_sentry_project_type;;
    description: "Sentry Service Desk: SEN  -
    label: Project Type
    Source: JIRA  -customfield_14963-
    Business Owner: nick@deel.com."
  }

  dimension: customfield_15041_sentry_environment {
    label: "Environment"
    group_label: "Sentry"
    type: string
    sql: ${TABLE}.customfield_15041_sentry_environment;;
    description: "Sentry Service Desk: SEN  -
    label: Environment
    Source: JIRA  -customfield_15041-
    Business Owner: nick@deel.com."
  }

  dimension: customfield_14965_15044__sentry_code_owner {
    label: "Code Owner"
    group_label: "Sentry"
    type: string
    sql: ${TABLE}.customfield_14965_15044__sentry_code_owner;;
    description: "Sentry Service Desk: SEN  -
    label: Code Owner
    Source: JIRA  -customfield_15044 & 14965-
    Business Owner: nick@deel.com."
  }

  dimension: customfield_14925_sentry_issue_link {
    label: "Sentry Issue Link"
    group_label: "Sentry"
    type: string
    sql: ${TABLE}.customfield_14925_sentry_issue_link;;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.sentry.io" height=16 width=16> {{ value }}</a> ;;
    description: "Sentry Service Desk: SEN  -
    label: Sentry Issue Link
    Source: JIRA  -customfield_14925-
    Business Owner: nick@deel.com."
  }

  dimension: customfield_14970_sentry_datadog_link {
    label: "Datadog Link"
    group_label: "Sentry"
    type: string
    sql: ${TABLE}.customfield_14970_sentry_datadog_link;;
    description: "Sentry Service Desk: SEN  -
    label: Datadog Link
    Source: JIRA  -customfield_14970-
    Business Owner: nick@deel.com."
  }

  dimension: customfield_17014_sentry_issue_type {
    label: "Sentry Issue Type"
    group_label: "Sentry"
    type: string
    sql: ${TABLE}.customfield_17014_sentry_issue_type;;
    description: "Sentry Service Desk: SEN  -
    label: Issue Type
    Source: JIRA  -customfield_17014-
    Business Owner: nick@deel.com."
  }

  dimension: amount_to_be_refunded {
    type: string
    sql: ${TABLE}.amount_to_be_refunded ;;
    description: "Service Desk: Amount to be Refunded -
    label: Amount to be Refunded -
    Source: JIRA  -customfield_10745-
    Business Owner: ."
  }


  dimension: is_l3_escalated {
    type: yesno
    sql: ${TABLE}.is_l3_escalated;;
    description: " Service Desk:  Yes if is escalated-l3 inside JIRA (Issue has tag escalated-l3) -
    Source: JIRA  - label escalated-l3 in issue_multiselect_history -
    Business Owner: ."
  }

  dimension: is_customer_request {
    type: yesno
    sql: ${TABLE}.is_customer_request;;
    description: "Service Desk: True if it is a Customer Request -
    label: Is Customer Request? -
    Source: JIRA  -customfield_10732 -
    Business Owner: ."
  }

  dimension: escalation_onhold_on_other_team {
    type: string
    group_label: "L3 Escalations"
    sql: ${TABLE}.escalation_onhold_on_other_team ;;
    description: "Service Desk: Escalation On Hold on Other team -
    label: Escalation On Hold on Other team  -
    Source: JIRA  -customfield_11145-
    Business Owner: ."
  }

  dimension: was_ever_onhold_on_3rd_party  {
    type: yesno
    sql:  ${TABLE}.was_ever_onhold_on_3rd_party;;
    description: "Service Desk: Yes if issue was ever on-hold on 3rd party (Escalated to NIUM) = (when customfield_11025 = 3rd Party) -
    Source: JIRA  -customfield_11025 from issue_field_history_fields -
    Business Owner: ."
  }

  dimension: was_ever_on_3rd_party_enquiry_status  {
    type: yesno
    sql:  ${TABLE}.was_ever_on_3rd_party_enquiry_status;;
    description: "Service Desk:  Yes if issue was ever on 'Enquiry' Status (Escalated to PSP) -
    Source: JIRA  -int_jira_deel_changelogs_fields -
    Business Owner: .."
  }

  dimension: count_linked_hoesd_issues {
    type: number
    sql: ${TABLE}.count_linked_hoesd_issues ;;
    description: "Service Desk:  How many HOESD tickets are linked to the issue? -
    Source: JIRA  - count aggregated of  project key = 'HOESD' in linked issues -
    Business Owner: ."
  }

  dimension: has_linked_hoesd_issues {
    type: yesno
    sql: ${TABLE}.has_linked_hoesd_issues ;;
    description: "Service Desk:  Flag (Y/N) - are there any linked HOESD issues? -
    Source: JIRA  - Flag if any of  project key = 'HOESD' in linked issues -
    Business Owner: ."
  }

########################
#---   DEEL ORg Chart--#
########################

  dimension: assignee_department {
    label: "Assignee Department"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_department ;;
    description: "Asignee Department defined in the Deel platform"
  }

  dimension: assignee_direct_manager_email {
    label: "Assignee Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_email ;;
    description: "Direct Manager email defined in the Deel platform"
  }

  dimension: assignee_direct_manager_name {
    label: "Assignee Direct Manager Name"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_name ;;
    description: "Direct Manager Name defined in the Deel platform"
  }

  dimension: reporter_department {
    label: "Reporter Department"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.reporter_department ;;
    description: "Reporter Department defined in the Deel platform"
  }

  dimension: reporter_direct_manager_email {
    label: "Reporter Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.reporter_direct_manager_email ;;
    description: "Reporter Direct Manager email defined in the Deel platform"
  }

  dimension: reporter_direct_manager_name {
    label: "Reporter Direct Manager Name"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.reporter_direct_manager_name ;;
    description: "Reporter Direct Manager Name defined in the Deel platform"
  }

  dimension: account_owner_department {
    label: "Account Owner Department"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.account_owner_department ;;
    description: "Account Owner Department defined in the Deel platform"
  }

  dimension: account_owner_direct_manager_email {
    label: "Account Owner Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.account_owner_direct_manager_email ;;
    description: "Account Owner Direct Manager email defined in the Deel platform"
  }

  dimension: account_owner_direct_manager_name {
    label: "Account Owner Direct Manager Name"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.account_owner_direct_manager_name ;;
    description: "Account Owner Direct Manager Name defined in the Deel platform"
  }

  dimension: l3_assignee_department {
    label: "L3 Assignee Department"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.l3_assignee_department ;;
    description: "L3 Asignee Department defined in the Deel platform"
  }

  dimension: L3_assignee_direct_manager_email {
    label: "L3 Assignee Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.l3_assignee_direct_manager_email ;;
    description: "Direct Manager email defined in the Deel platform"
  }

  dimension: L3_assignee_direct_manager_name {
    label: "L3 Assignee Direct Manager Name"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.l3_assignee_direct_manager_name ;;
    description: "Direct Manager Name defined in the Deel platform"
  }

######################
#---   SLAs       --#
######################

  dimension: is_coreops_sla_response_breached {
    type: yesno
    label: "SLA CoreOps - Is time to response breached?"
    group_label: "SLAs - Core OPS"
    sql: ${TABLE}.is_coreops_sla_response_breached;;
    description: "Calculate if ticket first response SLA is breached."
  }

  dimension: is_coreops_sla_resolution_breached {
    type: yesno
    label: "SLA CoreOps - Is time to resolution breached?"
    group_label: "SLAs - Core OPS"
    sql: ${TABLE}.is_coreops_sla_resolution_breached;;
    description: "Calculate if ticket time to resolution SLA is breached."
  }

  dimension: is_any_coreops_sla_breached {
    type: yesno
    label: "SLA CoreOps - Is any SLA breached?"
    group_label: "SLAs - Core OPS"
    sql: ${TABLE}.is_any_coreops_sla_breached;;
    description: "Calculate if any CoreOps SLA is breached."
  }

  dimension: department_resolution_time_stop_time {
    hidden: yes
    type: date_time
    label: "Department Resolution Time Stop Timestamp"
    group_label: "SLAs - Core OPS"
    sql: ${TABLE}.department_resolution_time_stop_time;;
    description: "Department Resolution Time Stop Timestamp to do calculations in jira_issues view on a ticket level for GSC."
  }

  dimension: has_embedded_payroll_enabled {
    type: yesno
    label: "Has Embedded Payroll Enabled?"
    sql: ${TABLE}.has_embedded_payroll_enabled;;
    description: "Boolean flag to identify if the embedded payroll is enabled.
          Embedded payroll replaces manual operations processes in GP product with self-service and automated payroll products"
  }

  dimension: is_platform_generated {
    type: yesno
    sql: ${TABLE}.is_platform_generated ;;
    description: "Service Desk: Boolean to indicate whether Jira ticket was created in the Admin platform -
    Source: JIRA  -customfield_14292-
    Business Owner: mark.barber@deel.com"
  }


  dimension_group: sla_target_end {
    group_label: "SLA Target End"
    type: time
    timeframes: [
      raw,
      date
    ]
    sql: ${TABLE}.sla_target_end ;;
    description: "Service Desk: SLA Target End -
    label: SLA Target End -
    Source: JIRA  -customfield_10023-
    Business Owner: ."
  }

######################
#---   FinCrime SD --#
######################


  dimension: fincrime_type_of_review_requested {
    label: "Fincrime Type of Review Requested"
    group_label: "FinCrime"
    type: string
    sql: ${TABLE}.fincrime_type_of_review_requested  ;;
    description: "FNCRM Desk: Categorical field which indicates the type of fincrime review requested on a ticket -
    label: Fincrime Type of Review Requested -
    Source: JIRA  -customfield_10652 or customfield_11055-
    Business Owner: raunaq.sawhney@deel.com."
  }

  dimension: fincrime_type_of_fraud_incident {
    label: "Fincrime Type of Fraud Incident"
    group_label: "FinCrime"
    type: string
    sql: ${TABLE}.fincrime_type_of_review_requested  ;;
    description: "FNCRM Desk: Categorical field which indicates the type of fincrime fraud incident on a ticket -
    label: Fincrime Account Count -
    Source: JIRA  -customfield_11167-
    Business Owner: raunaq.sawhney@deel.com."
  }

  dimension: fincrime_accounts_count {
    label: "Fincrime Account Count"
    group_label: "FinCrime"
    type: number
    sql: ${TABLE}.fincrime_accounts_count  ;;
    description: "FNCRM Desk: Numerical field which indicates the number of accounts being reviewed in the ticket -
    label: Fincrime Account Count -
    Source: JIRA  -customfield_10667-
    Business Owner: raunaq.sawhney@deel.com."
  }

  dimension: custom_fincrime_ops_case_category {
    label: "Fincrime OPS Case Category"
    group_label: "FinCrime"
    type: string
    sql: ${TABLE}.custom_fincrime_ops_case_category  ;;
    description: "This dimension categorizes FinCrime-related Jira issues into specific operational case types, based on issue type, labels, and project key. It is used to simplify reporting and analytics on the nature of FinCrime Ops tasks.

      **Category Logic:**

      - **SOP**: Issues with type `'FinTech - FinCrime Reviews SOP'`
      - **Sanctions**: Issues labeled with `'fincrime_sanctions_hit'` under the `'FinTech - FinCrime Reviews'` type
      - **PEP**: Issues labeled with `'fincrime_pep_review'` under the `'FinTech - FinCrime Reviews'` type
      - **CDD1**: Issues labeled with `'fincrime_general_cdd1'` under the `'FinTech - FinCrime Reviews'` type
      - **CDD2**: Issues labeled with `'fincrime_general_cdd2'` under the `'FinTech - FinCrime Reviews'` type
      - **FTI**: First-time invoices reviewed by the Compliance Team under project `'FNCRM'`
      - **Adverse Media**: Issues labeled with `'fincrime_adverse_media'`
      - **Fraud Incident Investigation**: Fraud incidents under project `'FNCRM'`
      - **Payment Review**: Internal-only reviews labeled with `'fincrime_payment_review'`
      - **2FA Reset**: 2FA Reset requests under project `'OSHD'`
      - **Data Review Request**: Data review issues under project `'OSHD'`
      - **EOR Entity Assignment**: EOR Entity Assignment where issue type = 'Fintech - FinCrime EOR Entity Assignment' under project `'OSHD'`
      - **Vendor Approval Request**: Vendor Approval or Due Diligence issues under project `'FNCRM'`
      - **Other**: All other issues that do not match the above conditions"
  }

######################
#---EOR Compliance---#
######################

  dimension: ec_team {
    group_label: "EOR Compliance Team"
    label: "EC Team"
    type: string
    sql: ${TABLE}.ec_team ;;
    description: "Service Desk: EOR Compliance Team for EC project-
    label: EOR COmpliance Team -
    Source: JIRA  -customfield_13780-
    Business Owner: Karl Hellström."
  }

  dimension: ec_legal_watch_team {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - Team"
    type: string
    sql: ${TABLE}.ec_legal_watch_team ;;
    description: "EC Project: Legal Watch - Team -
    label: Legal Watch - Team -
    Source: JIRA  - customfield_13790 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_kt_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for Knowledge Team"
    type: date
    sql: ${TABLE}.ec_kt_due_date ;;
    description: "EC Project: Due Date for Knowledge Team -
    label: Due Date for Knowledge Team -
    Source: JIRA  - customfield_13977 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_cfm_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for CFM"
    type: date
    sql: ${TABLE}.ec_cfm_due_date ;;
    description: "EC Project: Due Date for CFM -
    label: Due Date for CFM -
    Source: JIRA  - customfield_13976 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_prm_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for Payroll Review"
    type: date
    sql: ${TABLE}.ec_prm_due_date ;;
    description: "EC Project: Due Date for Payroll Review -
    label: Due Date for Payroll Review -
    Source: JIRA  - customfield_13974 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_legal_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for Legal"
    type: date
    sql: ${TABLE}.ec_legal_due_date ;;
    description: "EC Project: Due Date for Legal -
    label: Due Date for Legal -
    Source: JIRA  - customfield_13975 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_hrx_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for HRX"
    type: date
    sql: ${TABLE}.ec_hrx_due_date ;;
    description: "EC Project: Due Date for HRX -
    label: Due Date for HRX -
    Source: JIRA  - customfield_13973 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_effective_date {
    group_label: "EOR Compliance Team"
    label: "Effective Date"
    type: date
    sql: ${TABLE}.ec_effective_date ;;
    description: "EC Project: Effective Date -
    label: Effective Date -
    Source: JIRA  - customfield_13805 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_what_is_the_update {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What is the update? "
    type: string
    sql: ${TABLE}.ec_what_is_the_update ;;
    description: "EC Project: Legal Watch - What is the update? -
    label: Legal Watch - What is the update? -
    Source: JIRA  - customfield_13800 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_what_should_we_do {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What should we do about this? "
    type: string
    sql: ${TABLE}.ec_what_should_we_do ;;
    description: "EC Project: Legal Watch - What should we do about this? -
    label: Legal Watch - What should we do about this? -
    Source: JIRA  - customfield_13803 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_what_is_the_source {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What is the source? "
    type: string
    sql: ${TABLE}.ec_what_is_the_source ;;
    description: "EC Project: Legal Watch - What is the source? -
    label: Legal Watch - What is the source? -
    Source: JIRA  - customfield_13801 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_checklist {
    group_label: "EOR Compliance Team"
    label: "Checklist "
    type: string
    sql: ${TABLE}.ec_checklist ;;
    description: "EC Project: Checklist -
    label: Checklist -
    Source: JIRA  - customfield_10496-
    Business Owner: tiago@deel.com."
  }

  dimension: ec_product_line_affected {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What Product Lines does this affect? "
    type: string
    sql: ${TABLE}.ec_product_line_affected ;;
    description: "EC Project: Legal Watch - What Product Lines does this affect? -
    label: Legal Watch - What Product Lines does this affect? -
    Source: JIRA  - customfield_13802 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_legal_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible Legal"
    type: string
    sql: ${TABLE}.ec_legal_responsible ;;
    description: "EC Project: Legal Responsible -
    label: Legal Responsible -
    Source: JIRA  - customfield_13318 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_hrx_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible HRX"
    type: string
    sql: ${TABLE}.ec_hrx_responsible ;;
    description: "EC Project: HRX Responsible -
    label: HRX Responsible -
    Source: JIRA  - customfield_12524 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_prm_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible PRM"
    type: string
    sql: ${TABLE}.ec_prm_responsible ;;
    description: "EC Project: PRM Responsible -
    label: PRM Responsible -
    Source: JIRA  - customfield_11189 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_cfm_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible CFM"
    type: string
    sql: ${TABLE}.ec_cfm_responsible ;;
    description: "EC Project: CFM Responsible -
    label: CFM Responsible -
    Source: JIRA  - customfield_11188 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_kt_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible KT"
    type: string
    sql: ${TABLE}.ec_kt_responsible ;;
    description: "EC Project: Knowledge Team Responsible -
    label: Knowledge Team Responsible -
    Source: JIRA  - customfield_13984 -
    Business Owner: tiago@deel.com."
  }

  dimension: ec_bo_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible Backoffice Operations"
    type: string
    sql: ${TABLE}.ec_bo_responsible ;;
    description: "EC Project: Backoffice Operations Responsible -
    label: Backoffice Operations Team Responsible -
    Source: JIRA  - customfield_14569 -
    Business Owner: tiago@deel.com.  "
  }

  dimension: ec_enablement_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible Support Enablement"
    type: string
    sql: ${TABLE}.ec_enablement_responsible ;;
    description: "EC Project: Support Enablement Team Responsible -
    label: Support Enablement Team Responsible -
    Source: JIRA  - customfield_14568 -
    Business Owner: samuel.james@deel.com.   "
  }

  dimension: ec_enablement_success_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible Enablement & Success"
    type: string
    sql: ${TABLE}.ec_enablement_success_responsible ;;
    description: "EC Project: Enablement & Success Team Responsible -
    label: Enablement & Success Team Responsible -
    Source: JIRA  - customfield_14567 -
    Business Owner: samuel.james@deel.com.  "
  }

  dimension: ec_mobility_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible Mobility"
    type: string
    sql: ${TABLE}.ec_mobility_responsible ;;
    description: "EC Project: Mobility Team Responsible -
    label: Mobility Team Responsible -
    Source: JIRA  - customfield_14182 -
    Business Owner: samuel.james@deel.com.  "
  }

  dimension: ec_treasury_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible Treasury"
    type: string
    sql: ${TABLE}.ec_treasury_responsible ;;
    description: "EC Project: Treasury Team Responsible -
    label: Treasury Team Responsible -
    Source: JIRA  - customfield_12403 -
    Business Owner: samuel.james@deel.com.  "
  }

  dimension: list_of_impacted_users {
    group_label: "EOR Compliance Team"
    label: "List of Impacted Users"
    type: string
    sql: ${TABLE}.list_of_impacted_users ;;
    description: "List of Impacted Users -
    label: List of Impacted Users -
    Source: JIRA  - customfield_14410 -
    Business Owner: samuel.james@deel.com.  "
  }

  dimension: number_of_impacted_users {
    group_label: "EOR Compliance Team"
    label: "Number of Impacted Users"
    type: string
    sql: ${TABLE}.number_of_impacted_users ;;
    description: "Number of Impacted Users -
    label: Number of Impacted Users -
    Source: JIRA  - customfield_14482 -
    Business Owner: samuel.james@deel.com. "
  }


  dimension: ec_compliance_category_multi {
    group_label: "EOR Compliance Team"
    label: "Compliance Category Multi"
    type: string
    sql: ${TABLE}.ec_compliance_category_multi ;;
    description: "EC Project: Compliance Category Multi -
    label: Compliance Category Multi -
    Source: JIRA  - customfield_14483 -
    Business Owner: samuel.james@deel.com.  "
  }

  dimension: ec_compliance_category {
    group_label: "EOR Compliance Team"
    label: "Compliance Category"
    type: string
    sql: ${TABLE}.ec_compliance_category ;;
    description: "EC Project: Compliance Category  -
    label: Compliance Category  -
    Source: JIRA  - customfield_14396 -
    Business Owner: samuel.james@deel.com.  "
  }

  dimension: ec_compliance_announcement_date {
    group_label: "EOR Compliance Team"
    label: "Compliance Announcement Date"
    type: date
    sql: ${TABLE}.ec_compliance_announcement_date ;;
    description: "EC Project: Compliance Announcement Date-
    label: Compliance Announcement Date -
    Source: JIRA  - customfield_14336 -
    Business Owner: samuel.james@deel.com.  "
  }

  dimension: ec_compliance_release_date {
    group_label: "EOR Compliance Team"
    label: "Compliance Release Date"
    type: date
    sql: ${TABLE}.ec_compliance_release_date ;;
    description: "EC Project: Compliance Release Date  -
    label: Compliance Release Date  -
    Source: JIRA  - customfield_14335 -
    Business Owner: samuel.james@deel.com. "
  }

  dimension: customfield_14552_compsd_team {
    group_label: "EOR Compliance Team"
    label: "COMPSD Team"
    type: string
    sql: ${TABLE}.customfield_14552_compsd_team ;;
    description: "EC Project: COMPSD - Team  -
    label: COMPSD - Team  -
    Source: JIRA  - customfield_14552 -
    Business Owner: samuel.james@deel.com."
  }

  #################################
  #---Integrations Service DESK---#
  #################################

  dimension: is_integration_request_new_or_existing {
    group_label: "Integrations"
    label: "Integration Requests - New/Existing"
    type: string
    sql: ${TABLE}.is_integration_request_new_or_existing ;;
    description: "INTSD Project: Integration Requests - New/Existing -
    label: Integration Requests - New/Existing -
    Source: JIRA  - customfield_14926 -
    Business Owner: patrick.chontovski@deel.com."
  }

  dimension: integration_request_product {
    group_label: "Integrations"
    label: "Integration Requests - Product"
    type: string
    sql: ${TABLE}.integration_request_product ;;
    description: "INTSD Project: Integration Requests - Product -
    label: Integration Requests - Product -
    Source: JIRA  - customfield_14949 -
    Business Owner: patrick.chontovski@deel.com."
  }

  dimension: integration_request_deel_hr {
    group_label: "Integrations"
    label: "Integration Requests - Deel HR"
    type: string
    sql: ${TABLE}.integration_request_deel_hr ;;
    description: "INTSD Project: Integration Requests - Deel HR -
    label: Integration Requests - Deel HR -
    Source: JIRA  - customfield_14950 -
    Business Owner: patrick.chontovski@deel.com."
  }

  dimension: integration_request_eor {
    group_label: "Integrations"
    label: "Integration Requests - EOR"
    type: string
    sql: ${TABLE}.integration_request_eor ;;
    description: "INTSD Project: Integration Requests - EOR -
    label: Integration Requests - EOR -
    Source: JIRA  - customfield_14951 -
    Business Owner: patrick.chontovski@deel.com."
  }

  dimension: integration_request_gp {
    group_label: "Integrations"
    label: "Integration Requests - GP"
    type: string
    sql: ${TABLE}.integration_request_gp ;;
    description: "INTSD Project: Integration Requests - GP -
    label: Integration Requests - GP -
    Source: JIRA  - customfield_14952 -
    Business Owner: patrick.chontovski@deel.com."
  }

  dimension: integration_request_ic {
    group_label: "Integrations"
    label: "Integration Requests - IC"
    type: string
    sql: ${TABLE}.integration_request_ic ;;
    description: "INTSD Project: Integration Requests - IC -
    label: Integration Requests - IC -
    Source: JIRA  - customfield_14953 -
    Business Owner: patrick.chontovski@deel.com."
  }

  dimension: integration_request_peo {
    group_label: "Integrations"
    label: "Integration Requests - PEO"
    type: string
    sql: ${TABLE}.integration_request_peo ;;
    description: "INTSD Project: Integration Requests - PEO -
    label: Integration Requests - PEO -
    Source: JIRA  - customfield_14954 -
    Business Owner: patrick.chontovski@deel.com."
  }

  dimension: integration_request_shield {
    group_label: "Integrations"
    label: "Integration Requests - Shield"
    type: string
    sql: ${TABLE}.integration_request_shield ;;
    description: "INTSD Project: Integration Requests - Shield -
    label: Integration Requests - Shield -
    Source: JIRA  - customfield_14955 -
    Business Owner: patrick.chontovski@deel.com."
  }


  ###########################
  #---Global Service DESK---#
  ###########################

  dimension: gsc_okr_type {
    type: string
    label: "OKR Type"
    group_label: "GSC"
    sql: ${TABLE}.gsc_okr_type ;;
    description: "GSC Project: OKR Type  -
    Source: JIRA customfield_14013 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_weekly_score {
    type: number
    value_format: "0.00\%"
    label: "Weekly Score"
    group_label: "GSC"
    sql: ${TABLE}.gsc_weekly_score ;;
    description: "GSC Project: Weekly Score  -
    Source: JIRA customfield_14014 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_weekly_score_week {
    type: date_time
    label: "For which Week the score is provided"
    group_label: "GSC"
    sql: ${TABLE}.gsc_weekly_score_week ;;
    description: "GSC Project: For which Week the score is provided  -
    Source: JIRA customfield_14015 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_expense_decision {
    type: string
    label: "Expense Decision"
    group_label: "GSC"
    sql: ${TABLE}.gsc_expense_decision ;;
    description: "GSC Project: Expense Decision  -
    Source: JIRA customfield_14084 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_raised_by {
    type: string
    label: "Raised by"
    group_label: "GSC"
    sql: ${TABLE}.gsc_raised_by ;;
    description: "GSC Project: Raised by -
    Source: JIRA customfield_14078 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_country {
    type: string
    label: "Country"
    group_label: "GSC"
    sql: ${TABLE}.gsc_country ;;
    description: "GSC Project: Country -
    Source: JIRA customfield_12488 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_channel_raised {
    type: string
    label: "Channel in which it was raised"
    group_label: "GSC"
    sql: ${TABLE}.gsc_channel_raised ;;
    description: "GSC Project: Channel in which it was raised -
    Source: JIRA customfield_14079 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_link_to_slack {
    type: string
    label: "Link to slack channel"
    group_label: "GSC"
    sql: ${TABLE}.gsc_link_to_slack ;;
    description: "GSC Project: Link to slack channel -
    Source: JIRA customfield_14083 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_root_cause {
    type: string
    label: "Root cause of the request/escalation"
    group_label: "GSC"
    sql: ${TABLE}.gsc_root_cause ;;
    description: "GSC Project: Root cause of the request/escalation -
    Source: JIRA customfield_14080 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_team_to_action {
    type: string
    label: "Which team to action"
    group_label: "GSC"
    sql: ${TABLE}.gsc_team_to_action ;;
    description: "GSC Project: Which team to action -
    Source: JIRA customfield_14081 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_status_of_the_request {
    type: string
    label: "Status of the request"
    group_label: "GSC"
    sql: ${TABLE}.gsc_status_of_the_request ;;
    description: "GSC Project: Status of the request -
    Source: JIRA customfield_14082 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_request_is_related_to {
    type: string
    label: "What your request is related to"
    group_label: "GSC"
    sql: ${TABLE}.gsc_request_is_related_to ;;
    description: "GSC Project: What your request is related to -
    Source: JIRA customfield_12985 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_volumes_to_be_processed {
    type: string
    label: "Volumes to be processed"
    group_label: "GSC"
    sql: ${TABLE}.gsc_volumes_to_be_processed ;;
    description: "GSC Project: Volumes to be processed -
    Source: JIRA customfield_12986 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_contract_id {
    type: string
    label: "Contract ID"
    group_label: "GSC"
    sql: ${TABLE}.gsc_contract_id ;;
    description: "GSC Project: Contract ID -
    Source: JIRA customfield_11343 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_peo_request_type {
    type: string
    label: "Request Type - PEO"
    group_label: "GSC"
    sql: ${TABLE}.gsc_peo_request_type ;;
    description: "GSC Project: What your request is related to? -
    Source: JIRA customfield_14172 -
    Business Owner: natalia.lukianenko@deel.com"
  }

  dimension: gsc_quality_analyst {
    type: string
    label: "GSC Quality Analyst"
    group_label: "GSC"
    sql: ${TABLE}.gsc_quality_analyst ;;
    description: "GSC Project: GSC Quality Analyst-
    Source: JIRA customfield_15039 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_team {
    type: string
    label: "GSC Team"
    group_label: "GSC"
    sql: ${TABLE}.gsc_team ;;
    description: "GSC Project: GSC Team -
    Source: JIRA customfield_15040 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_15077_gsc_qc_final_decision {
    type: string
    label: "GSC QC Final Decision"
    group_label: "GSC"
    sql: ${TABLE}.customfield_15077_gsc_qc_final_decision ;;
    description: "GSC Project: GSC QC Final Decision-
    Source: JIRA customfield_15077 -
    Business Owner: abdur.siddiqui@deel.com"
  }


  dimension: customfield_15078_gsc_process {
    type: string
    label: "GSC Process"
    group_label: "GSC"
    sql: ${TABLE}.customfield_15078_gsc_process ;;
    description: "GSC Project: GSC Process -
    Source: JIRA customfield_15078 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_14900_gsc_rfp_root_cause {
    type: string
    label: "GSC RFP Root Cause"
    group_label: "GSC"
    sql: ${TABLE}.customfield_14900_gsc_rfp_root_cause ;;
    description: "GSC Project: GSC RFP Root Cause -
    Source: JIRA customfield_14900 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_15822_gsc_rfp_root_cause_2 {
    type: string
    label: "GSC RFP Root Cause 2"
    group_label: "GSC"
    sql: ${TABLE}.customfield_15822_gsc_rfp_root_cause_2 ;;
    description: "GSC Project: GSC RFP Root Cause 2 -
    Source: JIRA customfield_15822 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_15823_gsc_rfp_root_cause_3 {
    type: string
    label: "GSC RFP Root Cause 3"
    group_label: "GSC"
    sql: ${TABLE}.customfield_15823_gsc_rfp_root_cause_3 ;;
    description: "GSC Project: GSC RFP Root Cause 3 -
    Source: JIRA customfield_15823 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_11319_gsc_estimate_volumes_per_week_month {
    type: number
    label: "GSC Estimate Volumes per Week/Month"
    group_label: "GSC"
    sql: ${TABLE}.customfield_11319_gsc_estimate_volumes_per_week_month ;;
    description: "GSC Project: GSC What are the estimate volumes per week month -
    Source: JIRA customfield_11319 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension: customfield_11326_gsc_main_pocs_from_the_product_side {
    type: string
    label: "GSC Main Product POC"
    group_label: "GSC"
    sql: ${TABLE}.customfield_11326_gsc_main_pocs_from_the_product_side ;;
    description: "GSC Project: GSC Who are main POCs from the product side ? -
    Source: JIRA customfield_11326 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension: customfield_11327_gsc_specific_country_is_impacted {
    type: string
    label: "GSC Specific Country Impacted"
    group_label: "GSC"
    sql: ${TABLE}.customfield_11327_gsc_specific_country_is_impacted ;;
    description: "GSC Project: GSC Any specific Country is impacted -
    Source: JIRA customfield_11327 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension: customfield_14746_gsc_total_time_saved_in_hours_per_month {
    type: number
    label: "GSC Total Time Saved in Hours per Month"
    group_label: "GSC"
    sql: ${TABLE}.customfield_14746_gsc_total_time_saved_in_hours_per_month ;;
    description: "GSC Project: GSC Total Time Saved in hours per month -
    Source: JIRA customfield_14746 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension_group: customfield_17710_requested_date_gsc_to_fill_in {
    type: time
    label: "GSC Requested at"
    group_label: "GSC"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.customfield_17710_requested_date_gsc_to_fill_in ;;
    description: "GSC Project: GSC Requested date GSC to fill in -
    Source: JIRA customfield_17710 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension_group: customfield_17711_launched_date_gsc_to_fill_in {
    type: time
    label: "GSC Launched at"
    group_label: "GSC"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.customfield_17711_launched_date_gsc_to_fill_in ;;
    description: "GSC Project: GSC Launched date GSC to fill in -
    Source: JIRA customfield_17711 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension: customfield_17712_slack_channel_gsc_to_fill_in {
    type: string
    label: "GSC Slack Channel"
    group_label: "GSC"
    sql: ${TABLE}.customfield_17712_slack_channel_gsc_to_fill_in ;;
    description: "GSC Project: GSC Slack channel GSC to fill in -
    Source: JIRA customfield_17712 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension: customfield_17709_gsc_initiated_by {
    type: string
    label: "GSC Initiated By"
    group_label: "GSC"
    sql: ${TABLE}.customfield_17709_gsc_initiated_by ;;
    description: "GSC Project: GSC Initiated by -
    Source: JIRA customfield_17709 -
    Business Owner: nadia.alaee@deel.com"
  }

  dimension: customfield_17737_gsc_team_scope {
    type: string
    label: "GSC Team Scope"
    group_label: "GSC"
    sql: ${TABLE}.customfield_17737_gsc_team_scope ;;
    description: "GSC Project: GSC Team scope -
    Source: JIRA customfield_17737 -
    Business Owner: nadia.alaee@deel.com    "
  }

  dimension: customfield_18066_gsc_is_for_specific_client {
    type: yesno
    label: "GSC Is it for an Specific client?"
    group_label: "GSC"
    sql: ${TABLE}.customfield_18066_gsc_is_for_specific_client ;;
    description: "GSC Project: Is it for an Specific client? -
    Source: JIRA customfield_18066 -
    Business Owner: nadia.alaee@deel.com    "
  }

  dimension: customfield_18068_gsc_type_of_process {
    type: string
    label: "GSC Type of Process"
    group_label: "GSC"
    sql: ${TABLE}.customfield_18068_gsc_type_of_process ;;
    description: "GSC Project: Type of Process -
    Source: JIRA customfield_18068 -
    Business Owner: nadia.alaee@deel.com "
  }

  dimension: customfield_19023_gsc_rfp_escalation_team {
    type: string
    label: "GSC RFP Escalation Team"
    group_label: "GSC"
    sql: ${TABLE}.customfield_19023_gsc_rfp_escalation_team ;;
    description: "GSC Service Desk: GSC RFP Escalation Team  -
    label: GSC RFP Escalation Team -
    Source: JIRA  - customfield_19023 -
    Business Owner: susan.mbogo@deel.com"
  }

  dimension: customfield_14678_gsc_frequency {
    type: string
    label: "GSC Frequency"
    group_label: "GSC"
    sql: ${TABLE}.customfield_14678_gsc_frequency ;;
    description: "GSC Service Desk: GSC Frequency  -
    label: GSC Frequency -
    Source: JIRA  - customfield_14678 -
    Business Owner: susan.mbogo@deel.com"
  }

  dimension: customfield_15061_deal_desk_order_form_creation {
    type: string
    label: "Deal Desk Order Form Creation"
    group_label: "COHD"
    sql: ${TABLE}.customfield_15061_deal_desk_order_form_creation ;;
    description: "COHD Project: Deal Desk - Order Form Creation -
    Source: JIRA customfield_15061 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_15361_deal_desk_order_form_solved {
    type: string
    label: "Deal Desk Order Form Solved"
    group_label: "COHD"
    sql: ${TABLE}.customfield_15361_deal_desk_order_form_solved ;;
    description: "COHD Project: Deal Desk - Order Form Solved -
    Source: JIRA customfield_15361 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_17175_deal_desk_order_form_category {
    type: string
    label: "Deal Desk Order Form Category"
    group_label: "COHD"
    sql: ${TABLE}.customfield_17175_deal_desk_order_form_category ;;
    description: "COHD Project: Deal Desk - Order Form Category -
    Source: JIRA customfield_17175 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_17208_deal_desk_cpq_category {
    type: string
    label: "Deal Desk CPQ Category"
    group_label: "COHD"
    sql: ${TABLE}.customfield_17208_deal_desk_cpq_category ;;
    description: "COHD Project: Deal Desk - CPQ Category -
    Source: JIRA customfield_17208-
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: customfield_19057_cpq_sync_fail_reason {
    type: string
    label: "CPQ Sync Fail Reason"
    group_label: "COHD"
    sql: ${TABLE}.customfield_19057_cpq_sync_fail_reason ;;
    description: "COHD Project: CPQ Sync Fail Reason -
    Source: JIRA customfield_19057 -
    Business Owner: oleksandr.shtanoprud@deel.com"
  }

  ####IMMESC Immigration Project ##########

  dimension: customfield_19947_client_name {
    type: string
    label: "Client Name"
    group_label: "IMMESC"
    sql: ${TABLE}.customfield_19947_client_name ;;
    description: "IMMESC Project: Client Name -
    Source: JIRA customfield_19947 -
    Business Owner: ahmed.nadim@deel.com"
  }

  dimension: customfield_19948_case_link {
    type: string
    label: "Case Link"
    group_label: "IMMESC"
    sql: ${TABLE}.customfield_19948_case_link ;;
    description: "IMMESC Project: Case Link -
    Source: JIRA customfield_19948 -
    Business Owner: ahmed.nadim@deel.com"
  }

  dimension: customfield_19949_country_of_employment {
    type: string
    label: "Country of Employment"
    group_label: "IMMESC"
    sql: ${TABLE}.customfield_19949_country_of_employment ;;
    description: "IMMESC Project: Country of Employment -
    Source: JIRA customfield_19949 -
    Business Owner: ahmed.nadim@deel.com"
  }

  dimension: customfield_19950_case_type {
    type: string
    label: "Case Type"
    group_label: "IMMESC"
    sql: ${TABLE}.customfield_19950_case_type ;;
    description: "IMMESC Project: Case Type -
    Source: JIRA customfield_19950 -
    Business Owner: ahmed.nadim@deel.com"
  }

  dimension: customfield_19951_reason {
    type: string
    label: "Reason"
    group_label: "IMMESC"
    sql: ${TABLE}.customfield_19951_reason ;;
    description: "IMMESC Project: Reason -
    Source: JIRA customfield_19951 -
    Business Owner: ahmed.nadim@deel.com"
  }

  dimension: customfield_19952_source {
    type: string
    label: "Source"
    group_label: "IMMESC"
    sql: ${TABLE}.customfield_19952_source ;;
    description: "IMMESC Project: Source -
    Source: JIRA customfield_19952 -
    Business Owner: ahmed.nadim@deel.com"
  }

  dimension: customfield_19953_organization_id {
    type: string
    label: "Organization ID"
    group_label: "IMMESC"
    sql: ${TABLE}.customfield_19953_organization_id ;;
    description: "IMMESC Project: Organization ID -
    Source: JIRA customfield_19953 -
    Business Owner: ahmed.nadim@deel.com"
  }

  dimension: customfield_19921_roi_result {
    type: string
    label: "ROI Result"
    group_label: "IHI"
    sql: ${TABLE}.customfield_19921_roi_result ;;
    description: "IHI Project: ROI Result -
    Source: JIRA customfield_19921 -
    Business Owner: marina.leme@deel.com"
  }

  dimension: customfield_20640_blocked_reason {
    type: string
    label: "Blocked Reason"
    group_label: "IHI"
    sql: ${TABLE}.customfield_20640_blocked_reason ;;
    description: "IHI Project: Blocked Reason -
    Source: JIRA customfield_20640 -
    Business Owner: marina.leme@deel.com"
  }

  dimension_group: customfield_10357_start_date {
    label: "Start Date"
    group_label: "IHI"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.customfield_10357_start_date ;;
    description: "IHI Project: Start Date -
    Source: JIRA customfield_10357 -
    Business Owner: marina.leme@deel.com"
  }

  dimension: gsc_peo_case_chosen {
    type: string
    label: "Case Chosen"
    group_label: "GSC"
    sql: ${TABLE}.gsc_peo_case_chosen ;;
    description: "GSC Project: Case Chosen  -
    Source: JIRA customfield_14173 -
    Business Owner: natalia.lukianenko@deel.com"
  }

  dimension: gsc_peo_preferred_go_live_date {
    type: date_time
    label: "Preferred Start Date"
    group_label: "GSC"
    sql: ${TABLE}.gsc_peo_preferred_go_live_date ;;
    description: "GSC Project: Preferred Go-Live Date  -
    Source: JIRA customfield_14174 -
    Business Owner: natalia.lukianenko@deel.com"
  }

  dimension: gsc_peo_prospect_confirmation_date {
    type: date_time
    label: "Prospect Confirmation Date"
    group_label: "GSC"
    sql: ${TABLE}.gsc_peo_prospect_confirmation_date ;;
    description: "GSC Service Desk: Prospect Confirmation Date  -
    Date when prospect confirmed they wanted to go through the underwriting process -
    Source: JIRA  - customfield_14400 -
    Business Owner: sebastian.johnson@deel.com"
  }

  dimension: goisd_additional_score_1 {
    group_label: "GOISD"
    label: "Additional Score 1"
    type: number
    value_format: "0.00\%"
    sql: ${TABLE}.goisd_additional_score_1 ;;
    description: "GSC Service Desk: Additional Score 1 -
    label: Additional Score 1 -
    Source: JIRA  - customfield_14092 -
    Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: goisd_additional_score_2{
    group_label: "GOISD"
    label: "Additional Score 2"
    type: number
    value_format: "0.00\%"
    sql: ${TABLE}.goisd_additional_score_2 ;;
    description: "GSC Service Desk: Additional Score 2 -
    label: Additional Score 2 -
    Source: JIRA  - customfield_14095 -
    Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: goisd_pto_start_date{
    group_label: "GOISD"
    label: "PTO Start Date"
    type: date
    sql: ${TABLE}.goisd_pto_start_date ;;
    description: "GOISD Service Desk: PTO Start Date -
    label: GOISD - PTO Start Date -
    Source: JIRA  - customfield_14025 -
    Business Owner: marta.zyla@deel.com."
  }

  dimension: goisd_pto_end_date{
    group_label: "GOISD"
    label: "PTO End Date"
    type: date
    sql: ${TABLE}.goisd_pto_end_date ;;
    description: "GOISD Service Desk: PTO End Date -
    label: GOISD - PTO End Date -
    Source: JIRA  - customfield_14026 -
    Business Owner: marta.zyla@deel.com."
  }

  dimension: goisd_pto_days_requested{
    group_label: "GOISD"
    label: "Number of days requested"
    type: number
    sql: ${TABLE}.goisd_pto_days_requested ;;
    description: "GOISD Service Desk: Total number of days requested -
    label: GOISD - Total number of days requested -
    Source: JIRA  - customfield_14028 -
    Business Owner: marta.zyla@deel.com."
  }

  dimension: goisd_pto_category{
    group_label: "GOISD"
    label: "PTO Category"
    type: string
    sql: ${TABLE}.goisd_pto_category ;;
    description: "GOISD Service Desk: PTO Category -
    label: GOISD - PTO Category -
    Source: JIRA  - customfield_14027 -
    Business Owner: marta.zyla@deel.com."
  }

   dimension: customfield_16884_start_date {
    group_label: "GOISD"
    label: "Start date"
    type: date_time
    sql: ${TABLE}.customfield_16884_start_date ;;
    description: "GOISD Service Desk: Start date -
    Label: GOISD - Start date -
    Source: JIRA - customfield_16884 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_16885_end_date {
    group_label: "GOISD"
    label: "End date"
    type: date_time
    sql: ${TABLE}.customfield_16885_end_date ;;
    description: "GOISD Service Desk: End date -
    Label: GOISD - End date -
    Source: JIRA - customfield_16885 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19977_event_time {
    group_label: "GOISD"
    label: "Event time"
    type: date_time
    sql: ${TABLE}.customfield_19977_event_time ;;
    description: "GOISD Service Desk: Event time -
    Label: GOISD - Event time -
    Source: JIRA - customfield_19977 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19954_manager {
    group_label: "GOISD"
    label: "Manager"
    type: string
    sql: ${TABLE}.customfield_19954_manager ;;
    description: "GOISD Service Desk: Manager -
    Label: GOISD - Manager -
    Source: JIRA - customfield_19954 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19955_deduction_type {
    group_label: "GOISD"
    label: "Deduction type"
    type: string
    sql: ${TABLE}.customfield_19955_deduction_type ;;
    description: "GOISD Service Desk: Deduction type -
    Label: GOISD - Deduction type -
    Source: JIRA - customfield_19955 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19956_link_to_bug_outage {
    group_label: "GOISD"
    label: "Link to Bug / Outage"
    type: string
    sql: ${TABLE}.customfield_19956_link_to_bug_outage ;;
    description: "GOISD Service Desk: Link to Bug / Outage -
    Label: GOISD - Link to Bug / Outage -
    Source: JIRA - customfield_19956 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19957_link_to_hofy_support_ticket {
    group_label: "GOISD"
    label: "Link to Hofy Support Ticket"
    type: string
    sql: ${TABLE}.customfield_19957_link_to_hofy_support_ticket ;;
    description: "GOISD Service Desk: Link to Hofy Support Ticket -
    Label: GOISD - Link to Hofy Support Ticket -
    Source: JIRA - customfield_19957 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19958_link_to_project_output {
    group_label: "GOISD"
    label: "Link to Project Output"
    type: string
    sql: ${TABLE}.customfield_19958_link_to_project_output ;;
    description: "GOISD Service Desk: Link to Project Output -
    Label: GOISD - Link to Project Output -
    Source: JIRA - customfield_19958 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19959_other_link {
    group_label: "GOISD"
    label: "Other Link"
    type: string
    sql: ${TABLE}.customfield_19959_other_link ;;
    description: "GOISD Service Desk: Other Link -
    Label: GOISD - Other Link -
    Source: JIRA - customfield_19959 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19979_event_time_confirmation {
    group_label: "GOISD"
    label: "Event time confirmation"
    type: string
    sql: ${TABLE}.customfield_19979_event_time_confirmation ;;
    description: "GOISD Service Desk: Event time confirmation -
    Label: GOISD - Event time confirmation -
    Source: JIRA - customfield_19979 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19978_deduction_claim_in_mins {
    group_label: "GOISD"
    label: "Deduction claim (in mins)"
    type: number
    sql: ${TABLE}.customfield_19978_deduction_claim_in_mins ;;
    description: "GOISD Service Desk: Deduction claim (in mins) -
    Label: GOISD - Deduction claim (in mins) -
    Source: JIRA - customfield_19978 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19960_onb_support_process_affected {
    group_label: "GOISD"
    label: "ONB / ONB Support Process affected"
    type: string
    sql: ${TABLE}.customfield_19960_onb_support_process_affected ;;
    description: "GOISD Service Desk: ONB / ONB Support Process affected -
    Label: GOISD - ONB / ONB Support Process affected -
    Source: JIRA - customfield_19960 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19971_deduction_details {
    group_label: "GOISD"
    label: "Deduction details"
    type: string
    sql: ${TABLE}.customfield_19971_deduction_details ;;
    description: "GOISD Service Desk: Deduction details -
    Label: GOISD - Deduction details -
    Source: JIRA - customfield_19971 -
    Business Owner: olga.pastuszak@deel.com."
  }

  dimension: customfield_19970_team_impact {
    group_label: "GOISD"
    label: "Team impact"
    type: string
    sql: ${TABLE}.customfield_19970_team_impact ;;
    description: "GOISD Service Desk: Team impact -
    Label: GOISD - Team impact -
    Source: JIRA - customfield_19970 -
    Business Owner: olga.pastuszak@deel.com."
  }

  ############################
  #---Payroll        OSHD---#
  ############################


  dimension: payroll_product_area {
    type: string
    sql: ${TABLE}.payroll_product_area ;;
    description: "OSHD Service Desk: Payroll Product Area -
    label: Payroll Product Area -
    Source: JIRA  -customfield_10938 -
    Business Owner: ."

  }

  dimension: deel_payroll_product_area {
    type: string
    sql: ${TABLE}.customfield_16649_deel_payroll_product_area ;;
    description: "OSHD Service Desk: Deel Payroll Product Area -
    label: Deel Payroll Product Area -
    Source: JIRA  -customfield_16649 -
    Business Owner: ."

  }

  dimension: deel_payroll_product_line {
    type: string
    sql: ${TABLE}.customfield_16672_deel_payroll_product_line ;;
    description: "OSHD Service Desk: Deel Payroll Product Line -
    label: Deel Payroll Product Line -
    Source: JIRA  -customfield_16672 -
    Business Owner: ."

  }

  dimension: total_prms_per_country {
    label: "Total PRMs assigned to Employment Country"
    group_label: "GSC"
    type: number
    sql: ${TABLE}.total_prms_per_country ;;
    description: "Indicates the total number of PRMs assigned to the employment country field inserted in the jira ticket"
  }

  dimension: assigned_regional_leads_list {
    label: "Country Assigned RL"
    group_label: "GSC"
    type: string
    sql: ${TABLE}.assigned_regional_leads_list ;;
    description: "PRMs assigned in the People Assignment Manager to the specific country mentioned in the ticket"
  }

  dimension: assigned_team_leads_list {
    label: "Country Assigned TL"
    group_label: "GSC"
    type: string
    sql: ${TABLE}.assigned_team_leads_list ;;
    description: "PRMs assigned in the People Assignment Manager to the specific country mentioned in the ticket"
  }

  dimension: global_payroll_area {
    type: string
    sql: ${TABLE}.global_payroll_area ;;
    description: "OSHD Service Desk: Global Payroll Area -
    label: Global Payroll Area -
    Source: JIRA  -customfield_11225 -
    Business Owner: ."

  }

  dimension: global_payroll_urgency {
    type: string
    sql: ${TABLE}.global_payroll_urgency ;;
    description: "OSHD Service Desk: Global Payroll Urgency -
    label: Global Payroll Urgency -
    Source: JIRA  -customfield_10777 -
    Business Owner: ."

  }

  dimension: payroll_month {
    type: string
    sql: ${TABLE}.payroll_month;;
    description: "OSHD Service Desk: Payroll Month -
    label: Payroll Month -
    Source: JIRA  -customfield_10310 -
    Business Owner: ."
  }

  dimension: payroll_year {
    type: string
    sql: ${TABLE}payroll_year;;
    description: "OSHD Service Desk: Payroll Year -
    label: Payroll Year -
    Source: JIRA  -customfield_10903 -
    Business Owner: ."
  }



  ###################
  #---Product GTM---#
  ###################

  dimension: current_release_date {
    label: "Release Date"
    group_label: "GTM"
    type: date
    sql: ${TABLE}.current_release_date;;
    description: "GTM Release Date - JIRA Project Customfield"
  }

  dimension_group: first_release_date{
    label: "Original Release"
    group_label: "GTM"
    type: time
    datatype: datetime
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    sql: ${TABLE}.first_release_date ;;
  description: "GTM First original Release Date - JIRA Project Customfield"
  }

  dimension: release_pm {
    label: "Release PM"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.release_pm;;
  description: "GTM Release PM"
  }

  dimension: product_ops {
    label: "Product Ops"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_ops;;
    description: "GTM Product OPS"
  }

  dimension: release_tier {
    label: "Release Tier"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.release_tier;;
    description: "GTM Release Tier"
  }

  dimension: gtm_item {
    label: "Item"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_item;;
  description: " GTM Item customfield "
  }

  dimension: financial_implications {
    hidden:yes
    type: string
    sql: ${TABLE}.financial_implications;;
  description: "Indicates if Issue has Financial Implications"
  }

  dimension: caused_by_issue_financial_implications {
    label: "Financial Implications"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.caused_by_issue_financial_implications;;
    description: "GTM Financial Implications"
  }

  dimension: gtm_product_vertical {
    label: "Product Vertical"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_vertical;;
    description: "GTM Product Vertical"
  }

  dimension: gtm_product_team {
    label: "Product Team"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_team ;;
    description: "The GTM Product team"
  }

  dimension: gtm_product_sla_compliance {
    label: "Product SLA Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_sla_compliance;;
    description: "This field is one out of three responsible to define the Successful GTM compliance epic. It relates to when product provids documentation, confirms and involves stakeholders on time as per process's mandatory notice periods."
  }

  dimension: gtm_product_governance_compliance {
    label: "Product Governance Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_governance_compliance;;
    description: "This field is one out of three responsible to define the Successful GTM compliance epic. The logic for it is when product closed all product tickets before gtm epic went live and gtm epic transited into Live status without delay"
  }

  dimension: gtm_product_governance_epic_delays {
    label: "Product Governance Epic Delays"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_governance_epic_delays;;
    description: "This dimension is one of the 2 which define the GTM_PRODUCT_GOVERNANCE_COMPLIANCE (check this one for more info)"
  }

  dimension: gtm_product_governance_closed_tickets {
    label: "Product Governance Closed Tickets"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_governance_closed_tickets;;
    description: "This dimension is one of the 2 which define the GTM_PRODUCT_GOVERNANCE_COMPLIANCE (check this one for more info)"
  }

  dimension: gtm_release_type {
    label: "Release Type"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_release_type;;
    description: "GTM Project: Release Type  -
                  label: Release Type
                  Source: JIRA customfield_13863 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_rollout_plan {
    label: "Rollout Plan"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_rollout_plan;;
    description: "GTM Project: Rollout Plan -
                  label: Rollout Plan
                  Source: JIRA customfield_13864 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_director {
    label: "Product Director"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_director;;
    description: "GTM Project: Product Director -
                  label: Product Director
                  Source: JIRA customfield_13930 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_ops_manager {
    label: "Product Ops Manager"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_ops_manager;;
    description: "GTM Project: Product Ops Manager -
                  label: Product Ops Manager
                  Source: JIRA customfield_13929 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_feature {
    label: "Product Feature"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_feature ;;
    description: "GTM Project: Product Feature -
    label: Product Feature
    Source: JIRA customfield_14664 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_this_ticket_is_related_to {
    label: "This ticket is related to"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_this_ticket_is_related_to ;;
    description: "GTM Project: This ticket is related to -
    label: This ticket is related to
    Source: JIRA customfield_14698 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_pmm {
    label: "PMM"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_pmm ;;
    description: "GTM Project: PMM -
    label: PMM
    Source: JIRA customfield_14691 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_ops_pf {
    label: "Product ops PF"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_ops_pf ;;
    description: "GTM Project: Product ops PF -
    label: Product ops PF
    Source: JIRA customfield_14693 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_head {
    label: "Product Head"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_head ;;
    description: "GTM Project: Product Head -
    label: Product Head
    Source: JIRA customfield_14684 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_ops_gtm {
    label: "Product Ops GTM"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_ops_gtm ;;
    description: "GTM Project: Product Ops GTM -
    label: Product Ops GTM
    Source: JIRA customfield_14694 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_data_analyst {
    label: "Product Data Analyst"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_data_analyst ;;
    description: "GTM Project: Product Data Analyst -
    label: Product Data Analyst
    Source: JIRA customfield_14692 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_engineering_manager {
    label: "Engineering Manager"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_engineering_manager ;;
    description: "GTM Project: Engineering Manager -
    label: Engineering Manager
    Source: JIRA customfield_14687 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_engineering_director {
    label: "Engineering Director"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_engineering_director ;;
    description: "GTM Project: Engineering Director -
    label: Engineering Director
    Source: JIRA customfield_14686 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_lead_product_ops {
    label: "Lead Product Ops"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_lead_product_ops ;;
    description: "GTM Project: Lead Product Ops -
    label: Lead Product Ops
    Source: JIRA customfield_14695 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_designer {
    label: "Product Designer"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_designer ;;
    description: "GTM Project: Product Designer -
    label: Product Designer
    Source: JIRA customfield_14695 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_lead_designer {
    label: "Lead Designer"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_lead_designer ;;
    description: "GTM Project: Lead Designer -
    label: Lead Designer
    Source: JIRA customfield_14690 -
    Business Owner: Ivan Ivanko."
  }

  dimension: gtm_design_director {
    label: "Design Director"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_design_director ;;
    description: "GTM Project: Design Director -
    label: Design Director
    Source: JIRA customfield_14688 -
    Business Owner: Ivan Ivanko."
  }



  dimension: gtm_success_metric {
    label: "Success Metric"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_success_metric;;
    description: "GTM Project: Success Metric -
                  label: Success Metric
                  Source: JIRA customfield_13840 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_looker_metric {
    label: "Looker Metric"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_looker_metric;;
    description: "GTM Project: Looker Metric -
                  label: Looker Metric
                  Source: JIRA customfield_13844 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_success_status {
    label: "Success Status "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_success_status;;
    description: "GTM Project: Success Status -
                  label: Success Status
                  Source: JIRA customfield_13842 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: flag_if_any_of_the_following_apply_to_your_release {
    label: "Flag if any of the following apply to your release "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.flag_if_any_of_the_following_apply_to_your_release;;
    description: "GTM Project: GTM Project Flag if any of the following apply to your release details  -
                  label: Flag if any of the following apply to your release
                  Source: JIRA customfield_13878 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_who_is_impacted {
    label: "Who is Impacted?   "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_who_is_impacted;;
    description: "GTM Project: Who is Impacted? -
                  label: Who is Impacted?
                  Source: JIRA customfield_13868 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_who_is_impacted_additional_details {
    label: "Who is Impacted Additional Details?   "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_who_is_impacted_additional_details;;
    description: "GTM Project: Who is Impacted Additional Details -
                  label: Who is Impacted Additional Details
                  Source: JIRA customfield_13962 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_who_is_not_impacted {
    label: "Who is not Impacted?   "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_who_is_not_impacted;;
    description: "GTM Project: Who is not Impacted? -
                  label: Who is not Impacted?
                  Source: JIRA customfield_13869 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_rollout_plan_details {
    label: "Rollout Plan Details"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_rollout_plan_details;;
    description: "GTM Project: Rollout Plan Details -
                  label: Rollout Plan Details
                  Source: JIRA customfield_13867 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_confirm_if_any_implications_associated {
    label: "Confirm if any Finance/Legal/GDPR implications associated with this release?"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_confirm_if_any_implications_associated;;
    description: "GTM Project: Confirm Implications Associated -
                  label: Confirm if any Finance/Legal/GDPR implications associated with this release
                  Source: JIRA customfield_13870 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_release_friendly_name {
    label: "Release User Friendly Name"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_release_friendly_name;;
    description: "GTM Project: Release User Friendly Name -
                  label: Release User Friendly Name
                  Source: JIRA customfield_14594 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: product_feature_product_team {
    label: "Product Feature - Product Team"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_feature_product_team ;;
    description: "Product Team linked to GTM Product feature, based on the Product Org Spreadsheet."
  }

  dimension: product_feature_product_vertical {
    label: "Product Feature - Product Vertical"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_feature_product_vertical ;;
    description: "Product Vertical linked to GTM Product feature, based on the Product Org Spreadsheet."
  }

  dimension: product_feature_product_manager {
    label: "Product Feature - Product Manager"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_feature_product_manager ;;
    description: "Product Manager linked to GTM Product feature, based on the Product Org Spreadsheet."
  }

  dimension: product_feature_product_head {
    label: "Product Feature - Product Head"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_feature_product_head ;;
    description: "Product Head linked to GTM Product feature, based on the Product Org Spreadsheet."
  }

  dimension: product_feature_product_director {
    label: "Product Feature - Product Director"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_feature_product_director ;;
    description: "Product Director linked to GTM Product feature, based on the Product Org Spreadsheet."
  }

  dimension: product_feature_engineering_manager {
    label: "Product Feature - Engineering Manager"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_feature_engineering_manager ;;
    description: "Engineering Manager linked to GTM Product feature, based on the Product Org Spreadsheet."
  }

  dimension: product_feature_engineering_director {
    label: "Product Feature - Engineering Director"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.product_feature_engineering_director ;;
    description: "Engineering Director linked to GTM Product feature, based on the Product Org Spreadsheet."
  }

  dimension: customfield_10890_documentation_gtm {
    label: "Documentation GTM"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.customfield_10890_documentation_gtm;;
    description: "GTM Project: Documentation GTM -
                  label: Documentation GTM
                  Source: JIRA customfield_10890 &  customfield_11177-
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_comms_date_1 {
    label: "Comms Date 1"
    group_label: "GTM"
    type: date
    sql: ${TABLE}.gtm_comms_date_1;;
    description: "GTM Project: Comms Date 1 -
                  label: Comms Date 1
                  Source: JIRA customfield_14595 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_comms_date_2 {
    label: "Comms Date 2"
    group_label: "GTM"
    type: date
    sql: ${TABLE}.gtm_comms_date_2;;
    description: "GTM Project: Comms Date 2 -
                  label: Comms Date 2
                  Source: JIRA customfield_14596 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_comms_date_3 {
    label: "Comms Date 3"
    group_label: "GTM"
    type: date
    sql: ${TABLE}.gtm_comms_date_3;;
    description: "GTM Project: Comms Date 3 -
                  label: Comms Date 3
                  Source: JIRA customfield_14597 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_comms_date_4 {
    label: "Comms Date 4"
    group_label: "GTM"
    type: date
    sql: ${TABLE}.gtm_comms_date_4;;
    description: "GTM Project: Comms Date 4 -
                  label: Comms Date 4
                  Source: JIRA customfield_14598 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_comms_date_5 {
    label: "Comms Date 5"
    group_label: "GTM"
    type: date
    sql: ${TABLE}.gtm_comms_date_5;;
    description: "GTM Project: Comms Date 5 -
                  label: Comms Date 5
                  Source: JIRA customfield_14599 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_release_require_comms_to_be_sent {
    label: "Release will require comms to be sent?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.gtm_release_require_comms_to_be_sent;;
    description: "GTM Project: Release will require comms to be sent? -
                  label: Release will require comms to be sent?
                  Source: JIRA customfield_14600 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_comms_notes {
    label: "Comms Notes"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_comms_notes;;
    description: "GTM Project: Comms Notes -
                  label: Comms Notes
                  Source: JIRA customfield_14601 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_release_caused_by_compliance_reason {
    label: "Release caused by compliance reason?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.gtm_release_caused_by_compliance_reason;;
    description: "GTM Project: Release caused by compliance reason? -
                  label: Release caused by compliance reason?
                  Source: JIRA customfield_14602 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_compliance_related_details {
    label: "Compliance-related details"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_compliance_related_details;;
    description: "GTM Project: Compliance-related details -
                  label: Compliance-related details
                  Source: JIRA customfield_14603 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_release_impact_scale {
    label: "Release impact scale"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_release_impact_scale;;
    description: "GTM Project: Release impact scale -
                label: Release impact scale
                Source: JIRA customfield_14604 -
                Business Owner: Ivan Ivanko."
  }

  dimension: customfield_10820_gtm_release_figma_link {
    label: "Release Figma link"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.customfield_10820_gtm_release_figma_link;;
    description: "GTM Project: Release Figma link GTM -
                label: Release Figma link GTM
                Source: JIRA customfield_10820 -
                Business Owner: Ivan Ivanko."
  }

  dimension: customfield_18561_mkt_client_change_log {
    label: "GTM - [Marketing] Client Change Log"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.customfield_18561_mkt_client_change_log;;
    description: "GTM Project: [Marketing] Client Change Log -
    label: GTM - [Marketing] Client Change Log
    Source: JIRA customfield_18561 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19089_changes_add_remove_feature {
    label: "GTM - Does this change add or remove a feature/workflow?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19089_changes_add_remove_feature;;
    description: "GTM Project: Does this change add or remove a feature/workflow? -
    label: GTM - Does this change add or remove a feature/workflow?
    Source: JIRA customfield_19089 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19157_user_impact_benefits {
    label: "GTM - User Impact & Benefits"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19157_user_impact_benefits;;
    description: "GTM Project: User Impact & Benefits -
    label: GTM - User Impact & Benefits
    Source: JIRA customfield_19157 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19158_is_change_related_to_comp_legal_sec {
    label: "GTM - Is this change related to compliance, legal, or security?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19158_is_change_related_to_comp_legal_sec;;
    description: "GTM Project: Is this change related to compliance, legal, or security? -
    label: GTM - Is this change related to compliance, legal, or security?
    Source: JIRA customfield_19158 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19159_change_affects_customer_data {
    label: "GTM - Does this change affect how customer data is stored, accessed, or secured?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19159_change_affects_customer_data;;
    description: "GTM Project: Does this change affect how customer data is stored, accessed, or secured? -
    label: GTM - Does this change affect how customer data is stored, accessed, or secured?
    Source: JIRA customfield_19159 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19160_is_change_required_by_new_regulations {
    label: "GTM - Is this change required due to new regulations (e.g., tax law updates, labor law compliance)?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19160_is_change_required_by_new_regulations;;
    description: "GTM Project: Is this change required due to new regulations (e.g., tax law updates, labor law compliance)? -
    label: GTM - Is this change required due to new regulations (e.g., tax law updates, labor law compliance)?
    Source: JIRA customfield_19160 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19161_will_customer_inaction_result_in_risks {
    label: "GTM - Will inaction by customers result in compliance risks or service disruptions?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19161_will_customer_inaction_result_in_risks;;
    description: "GTM Project: Will inaction by customers result in compliance risks or service disruptions? -
    label: GTM - Will inaction by customers result in compliance risks or service disruptions?
    Source: JIRA customfield_19161 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19162_change_require_customer_action {
    label: "GTM - Change requires customer action (settings/workflows/data migration) OR disrupts existing process/integration OR creates confusion/friction/downtime?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19162_change_require_customer_action;;
    description: "GTM Project: Change requires customer action (settings/workflows/data migration) OR disrupts existing process/integration OR creates confusion/friction/downtime? -
    label: GTM - Change requires customer action (settings/workflows/data migration) OR disrupts existing process/integration OR creates confusion/friction/downtime?
    Source: JIRA customfield_19162 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19163_changes_introduce_new_feature {
    label: "GTM - Does this change introduce a new value-add feature customers should know about?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19163_changes_introduce_new_feature;;
    description: "GTM Project: Does this change introduce a new value-add feature customers should know about? -
    label: GTM - Does this change introduce a new value-add feature customers should know about?
    Source: JIRA customfield_19163 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19164_release_affects_pre_built {
    label: "GTM - Release affects pre-built client integrations in the Deel Apps & Integration section (App Store)?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19164_release_affects_pre_built;;
    description: "GTM Project: Release affects pre-built client integrations in the Deel Apps & Integration section (App Store)? -
    label: GTM - Release affects pre-built client integrations in the Deel Apps & Integration section (App Store)?
    Source: JIRA customfield_19164 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19165_requires_in_product_informational_content {
    label: "GTM - Requires in-product informational content?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19165_requires_in_product_informational_content;;
    description: "GTM Project: Requires in-product informational content? -
    label: GTM - Requires in-product informational content?
    Source: JIRA customfield_19165 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19166_release_has_major_ux_changes {
    label: "GTM - Release has major UI/UX changes (rearranging / consolidating features, menus, action buttons)?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19166_release_has_major_ux_changes;;
    description: "GTM Project: Release has major UI/UX changes (rearranging / consolidating features, menus, action buttons)? -
    label: GTM - Release has major UI/UX changes (rearranging / consolidating features, menus, action buttons)?
    Source: JIRA customfield_19166 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19167_release_is_revenue_generating {
    label: "GTM - Release is revenue generating OR pricing change release?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19167_release_is_revenue_generating;;
    description: "GTM Project: Release is revenue generating OR pricing change release? -
    label: GTM - Release is revenue generating OR pricing change release?
    Source: JIRA customfield_19167 -
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_19168_adds_new_earnings_information {
    label: "GTM - Adds 'New earnings information' (using price component)?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19168_adds_new_earnings_information ;;
    description: "GTM Project: Adds 'New earnings information' (using price component)?\nSource: JIRA customfield_19168\nBusiness Owner: Ivan Ivanko."
  }

  dimension: customfield_19169_add_items_for_you_today {
    label: "GTM - Adds item(s) to 'For you today' widget?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19169_add_items_for_you_today ;;
    description: "GTM Project: Adds item(s) to 'For you today' widget?\nSource: JIRA customfield_19169\nBusiness Owner: Ivan Ivanko."
  }

  dimension: customfield_19170_adopting_a_product_framework {
    label: "GTM - Are you releasing or adopting a Product Framework?"
    group_label: "GTM"
    type: yesno
    sql: ${TABLE}.customfield_19170_adopting_a_product_framework ;;
    description: "GTM Project: Are you releasing or adopting a Product Framework?\nSource: JIRA customfield_19170\nBusiness Owner: Ivan Ivanko."
  }

  dimension: customfield_19188_product_mkt_risk_score_tech {
    label: "GTM - Product Marketing Risk Score [tech]"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.customfield_19188_product_mkt_risk_score_tech ;;
    description: "GTM Project: Product Marketing Risk Score [tech]\nSource: JIRA customfield_19188\nBusiness Owner: Ivan Ivanko."
  }

  dimension: customfield_19189_pmm_poc {
    label: "GTM - PMM POC"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.customfield_19189_pmm_poc ;;
    description: "GTM Project: PMM POC\nSource: JIRA customfield_19189\nBusiness Owner: Ivan Ivanko."
  }

  dimension: customfield_19190_additional_pmm_poc {
    label: "GTM - Additional PMM POC"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.customfield_19190_additional_pmm_poc ;;
    description: "GTM Project: Additional PMM POC\nSource: JIRA customfield_19190\nBusiness Owner: Ivan Ivanko."
  }

  dimension: customfield_20409_feature_adoption_baseline {
    label: "Feature adoption baseline"
    group_label: "GTM"
    type: number
    sql: ${TABLE}.customfield_20409_feature_adoption_baseline / 100.0;;
    value_format: "0.0%"
    description: "GTM Project: Feature adoption baseline
    label: GTM - Feature adoption baseline
    Source: JIRA customfield_20409
    Business Owner: Ivan Ivanko."
  }

  dimension: customfield_20410_feature_adoption_target {
    label: "Feature adoption target"
    group_label: "GTM"
    type: number
    sql: ${TABLE}.customfield_20410_feature_adoption_target / 100.0;;
    value_format: "0.0%"
    description: "GTM Project: Feature adoption target
    label: GTM - Feature adoption target
    Source: JIRA customfield_20410
    Business Owner: Ivan Ivanko."
  }


  dimension: number_of_questions_processed {
    label: "RFP - Number of Questions Processed "
    type: number
    sql: ${TABLE}.number_of_questions_processed;;
    description: "RSD Project: Number of Questions Processed -
    label: Number of Questions Processed
    Source: JIRA customfield_14708 -
    Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: number_of_questions_in_questionnaire {
    label: "RFP - Number of questions in questionnaire "
    group_label: "RSD"
    type: number
    sql: ${TABLE}.number_of_questions_in_questionnaire;;
    description: "RSD Project: RFP - Number of questions in questionnaire -
    label: RFP - Number of questions in questionnaire
    Source: JIRA customfield_14901 -
    Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: customfield_15142_number_of_questions_escalated {
    label: "RFP - Number of questions Escalated "
    group_label: "RSD"
    type: number
    sql: ${TABLE}.customfield_15142_number_of_questions_escalated;;
    description: "RSD Project: RFP - Number of questions Escalated -
    label: RFP - Number of questions Escalated
    Source: JIRA customfield_15142 -
    Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: customfield_14061_select_the_applicable_solution {
    label: "Select Applicable Solution "
    group_label: "RSD"
    type: string
    sql: ${TABLE}.customfield_14061_select_the_applicable_solution;;
    description: "RSD Project: Select the Applicable Solution -
    label: RSD - Select the Applicable Solution
    Source: JIRA customfield_14061 -
    Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: customfield_12850_sfdc_link {
    label: "RFP - SFDC Link "
    group_label: "RSD"
    type: string
    sql: ${TABLE}.customfield_12850_sfdc_link;;
    html: <a href="{{ value }}" target="_blank">🔗 {{ value }}</a> ;;
    description: "RSD Project: RFP - SFDC Link -
    label: RFP - SFDC Link
    Source: JIRA customfield_12850 -
    Business Owner: sudheer.abbaraju@deel.com."
  }

  dimension: customfield_21136_google_drive_link {
    label: "RFP - Google Drive Link "
    group_label: "RSD"
    type: string
    sql: ${TABLE}.customfield_21136_google_drive_link;;
    html: <a href="{{ value }}" target="_blank">🔗 {{ value }}</a> ;;
    description: "RSD Project: RFP - Google Drive Link -
    label: RFP - Google Drive Link
    Source: JIRA customfield_21136 -
    Business Owner: sudheer.abbaraju@deel.com."
  }

  dimension: customfield_21137_skypher_link {
    label: "RFP - Skypher Link "
    group_label: "RSD"
    type: string
    sql: ${TABLE}.customfield_21137_skypher_link;;
    html: <a href="{{ value }}" target="_blank">🔗 {{ value }}</a> ;;
    description: "RSD Project: RFP - Skypher Link -
    label: RFP - Skypher Link
    Source: JIRA customfield_21137 -
    Business Owner: sudheer.abbaraju@deel.com."
  }

  dimension: customfield_19518_monthly_automation_hours {
    label: "Monthly Automation Hours "
    group_label: "PSP"
    type: string
    sql: ${TABLE}.customfield_19518_monthly_automation_hours;;
    description: "PSP Project: Monthly Automation Hours -
    label: Monthly Automation Hours
    Source: JIRA customfield_19518 -
    Business Owner: oleksandr.shtanoprud@deel.com."
  }

  dimension: gtm_stakeholder_governance_closed_tickets {
    label: "Stakeholder Governance Closed Tickets"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_stakeholder_governance_closed_tickets;;
    description: "This field is one out of three responsible to define the Successful GTM compliance epic. The logic for it is to track if stakeholder tickets were closed before the gtm epic went live."
  }

  dimension: gtm_successful_compliance {
    label: "Successful Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_successful_compliance;;
    description: "This field defines if the GTM epic was compliant or not. It is defined based on the following fields : gtm_product_governance_compliance, gtm_product_governance_epic_delays and gtm_stakeholder_governance_closed_tickets"
  }

  dimension: gtm_ticket_type {
    label: "GTM Ticket Type"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_ticket_type;;
    description: "This filed is used to identify the type of GTM ticket."
  }

  dimension: gtm_stakeholder_ticket_type {
    label: "Stakeholder Ticket Type"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_stakeholder_ticket_type;;
    description: "This filed is used to identify the type of stakeholder this ticket relates to. Currently used only for the GTM JIRA project."
  }

  dimension: gtm_stakeholder_governance_team_level_compliance {
    label: "Stakeholder Governance - Team Level Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_stakeholder_governance_team_level_compliance;;
    description: "This field is used only in the GTM JIRA project and with it we can identify on ticket level, if the responsible stakeholder met the compliance criteria or not."
  }

  dimension: caused_by_issue_ids {
    group_label: "GTM"
    type: string
    sql: ${TABLE}.caused_by_issue_ids;;
    description: "GTM Caused by Issue IDs"
  }

  dimension: caused_by_issue_keys {
    group_label: "GTM"
    type: string
    sql: ${TABLE}.caused_by_issue_keys;;
    description: "GTM Caused by Issue Keys"
  }

  dimension: caused_by_issue_statuses {
    group_label: "GTM"
    type: string
    sql: ${TABLE}.caused_by_issue_statuses;;
    description: "GTM Cause by Issue Statuses"
  }

  ##################
  #       CXAA    -#
  ##################

  dimension: cxaa_request_type {
    type: string
    label: "Automations Request Type"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_request_type ;;
    description: "CXAA Project: Request Type -
    label: Automations Request Type -
    Source: JIRA  -customfield_12692 -
    Business Owner: Juraj Podgajski."

  }

  dimension: cxaa_root_cause {
    type: string
    label: "Automations Root Cause"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_root_cause ;;
    description: "CXAA Project: Root Cause -
    label: Automations Root Cause -
    Source: JIRA  -customfield_12704 -
    Business Owner: Juraj Podgajski."

  }

  dimension: cxaa_root_cause_comment {
    type: string
    label: "Automations Root Cause Comment"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_root_cause_comment ;;
    description: "CXAA Project: Root Cause Comment-
    label: Automations Root Cause Comment -
    Source: JIRA  -customfield_12705 -
    Business Owner: Juraj Podgajski."

  }

  dimension: cxaa_system {
    type: string
    label: "Automations System"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_system ;;
    description: "CXAA Project: System -
    label: Automations System -
    Source: JIRA  -customfield_14502 -
    Business Owner: Juraj Podgajski."
  }

  dimension: cxaa_system_subcategory {
    type: string
    label: "Automations System SubCategory"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_system_subcategory ;;
    description: "CXAA Project: System SubCategory -
                  label: System SubCategory -
                  Source: JIRA  combination of -customfield_14503, customfield_14504, customfield_14505,
                  customfield_14509, customfield_14510-
                  Business Owner: Juraj Podgajski."
  }

    ########################
  #       CX Enablement    -#
  ##########################

  dimension: cx_exnablement_pod_role {
    type: string
    label: "Enablement Pod/Role"
    sql: ${TABLE}.cx_exnablement_pod_role ;;
    description: "CXEN Project: Enablement Pod/Role -
    label: Enablement Pod/Role -
    Source: JIRA  combination of -customfield_13558, customfield_14512-
    Business Owner: viviana.mira@deel.com."
  }

  dimension: cx_request_type_training {
    type: string
    label: "CX Training - Request Type "
    sql: ${TABLE}.cx_request_type_training ;;
    description: "CXEN Project: Request Type - CX Training -
    label: Request Type - CX Training -
    Source: JIRA  -customfield_14506-
    Business Owner: viviana.mira@deel.com."
  }


################################
#  GLOBAL MOBILITY DIMENSIONS  #
################################

  dimension: gm_contract_id {
    type: string
    label: "GM Contract ID"
    group_label: "Global Mobility"
    sql: ${TABLE}.gm_contract_id ;;
    description: "Contract ID for visa being serviced by GM"
  }

  dimension: gm_country {
    type: string
    label: "Visa Country"
    group_label: "Global Mobility"
    sql: ${TABLE}.gm_country ;;
    description: "Country for visa being serviced by GM"
  }

  dimension: gm_request_type {
    type: string
    label: "GM Request Type"
    group_label: "Global Mobility"
    sql: ${TABLE}.gm_request_type ;;
    description: "Main-category for Mobility Tickets"
  }

  dimension: gm_request_subtype {
    type: string
    label: "GM Request Sub-Type"
    group_label: "Global Mobility"
    sql: ${TABLE}.gm_request_subtype ;;
    description: "Sub-category for Mobility Tickets"
  }

  dimension: gm_visa_type_array {
    type: string
    label: "Visa Type"
    group_label: "Global Mobility"
    sql: ${TABLE}.gm_visa_type_array ;;
    description: "Type of visa being serviced by GM"
  }

  dimension: gm_internal_visa {
    type: yesno
    label: "Internal Visa"
    group_label: "Global Mobility"
    sql: ${TABLE}.gm_internal_visa ;;
    description: "Indicates whether ther visa being serviced by GM is for an internal employee"
  }

  dimension: global_mobility_work_reason {
    type: string
    label: "GM: Work Reason"
    group_label: "Global Mobility"
    sql: ${TABLE}.global_mobility_work_reason ;;
    description: "Service Desk: Global Mobility Work Reason -
                  Source: JIRA  -customfield_13521-
                  Business Owner: Mikita Manichau"
  }

  dimension: global_mobility_ticket_category {
    type: string
    label: "GM: Ticket Category"
    group_label: "Global Mobility"
    sql: ${TABLE}.global_mobility_ticket_category ;;
    description: "Service Desk: Global Mobility Ticket Category -
                  Source: JIRA  -customfield_14202-
                  Business Owner: rosa.scheepers@deel.com."
  }

  dimension: global_mobility_work_type {
    type: string
    label: "GM: Work Type"
    group_label: "Global Mobility"
    sql: ${TABLE}.global_mobility_work_type ;;
    description: "Service Desk: Global Mobility Work Type -
                  Source: JIRA  -customfield_14310-
                  Business Owner: Mikita Manichau"
  }

  dimension: global_mobility_quarter {
    type: string
    label: "GM: Quarter"
    group_label: "Global Mobility"
    sql: ${TABLE}.global_mobility_quarter ;;
    description: "Service Desk: Global Mobility Quarter -
                  Source: JIRA  -customfield_13517-
                  Business Owner: Mikita Manichau"
  }

  dimension: global_mobility_team {
    type: string
    label: "GM: Team"
    group_label: "Global Mobility"
    sql: ${TABLE}.global_mobility_team ;;
    description: "Service Desk: Global Mobility Team -
                  Source: JIRA  -customfield_14308-
                  Business Owner: Mikita Manichau"
  }

  dimension: global_mobility_environment {
    type: string
    label: "GM: Environment"
    group_label: "Global Mobility"
    sql: ${TABLE}.global_mobility_environment ;;
    description: "Service Desk: Global Mobility Environment -
                  Source: JIRA  -customfield_14309-
                  Business Owner: Mikita Manichau"
  }


  dimension_group: gm_visa_issuance_date {
    label: "Visa Issuance Date"
    group_label: "Global Mobility"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.gm_visa_issuance_date ;;
    description: "Date the visa was issued by country to beneficiary"
  }

  dimension_group: gm_visa_expiration_date {
    label: "Visa Expiration Date"
    group_label: "Global Mobility"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]

    sql: ${TABLE}.gm_visa_expiration_date ;;
    description: "Date the visa expires"
  }

  dimension_group: gm_pa_fee_invoice_issued_date {
    label: "Primary Applicant Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.gm_pa_fee_invoice_issued_date ;;
    description: "Date invoice was issued for the primary applicant fee"
  }

  dimension_group: gm_dep_fee_invoice_issued_date {
    label: "Per Dependent Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]

    sql: ${TABLE}.gm_dep_fee_invoice_issued_date ;;
    description: "Date invoice was issued for the per dependent fee"
  }

  dimension_group: gm_doc_fee_invoice_issued_date {
    label: "Documentation Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.gm_doc_fee_invoice_issued_date ;;
    description: "Date invoice was issued for the documentation fee"
  }

  dimension_group: gm_cancellation_fee_invoice_issued_date {
    label: "Cancellation Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.gm_cancellation_fee_invoice_issued_date ;;
    description: "Date invoice was issued for the cancellation fee"
  }

################################
#  RISK REPORTING DIMENSIONS  #
################################

  dimension: rr_department {
    type: string
    label: "N1 Department"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_department ;;
    description: "Risk Reporting Project Department (customfield_10125)"
  }

  dimension: rr_what_kind_of_op_risk {
    type: string
    label: "What kind of operational risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_what_kind_of_op_risk ;;
    description: "Risk Reporting Project Kind of Risk (customfield_10288)"
  }

  dimension: rr_data_breach_has_occured {
    type: string
    label: "Is data breach has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_data_breach_has_occured ;;
    description: "Risk Reporting Project Data Breach (customfield_10294)"
  }

  dimension: rr_kind_of_third_party_risk {
    type: string
    label: "What kind of third party risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_third_party_risk ;;
    description: "Risk Reporting Project Kind of 3rd Party Risk (customfield_10289)"
  }

  dimension: rr_kind_of_tech_risk {
    type: string
    label: "What kind of technology risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_tech_risk ;;
    description: "Risk Reporting Project Kind of tech Risk (customfield_10290)"
  }

  dimension: rr_kind_of_data_risk {
    type: string
    label: "What kind of data risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_data_risk ;;
    description: "Risk Reporting Project Kind of Data Risk (customfield_10291)"
  }

  dimension: rr_kind_of_regulotaroy_risk {
    type: string
    label: "What kind of regulatory risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_regulotaroy_risk ;;
    description: "Risk Reporting Project Kind of Regulatory Risk (customfield_10293)"
  }

  dimension: rr_kind_of_data_breach {
    type: string
    label: "What kind of data breach has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_data_breach ;;
    description: "Risk Reporting Project Kind of Data Breach (customfield_10295)"
  }

  dimension: rr_description_of_impact {
    type: string
    label: "Description of Impact"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_description_of_impact ;;
    description: "Risk Reporting Project Impact Description (customfield_10298)"
  }

  dimension: rr_usd_amount_financial_impact {
    type: string
    label: "Do you know the approximate amount in USD for this financial impact?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_usd_amount_financial_impact ;;
    description: "Risk Reporting Project USD Financial Impact (customfield_10299)"
  }

  dimension: rr_number_of_users_affected {
    type: string
    label: "Do you know the approximate number of users affected by this incident?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_number_of_users_affected ;;
    description: "Risk Reporting Project Number of Users Affected (customfield_10301)"
  }

  dimension: rr_impact_type {
    type: string
    label: "Select the impact type/s that caused by this incident"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_impact_type ;;
    description: "Risk Reporting Project Impact Type (customfield_10297)"
  }

  dimension: rr_risk_severity {
    type: string
    label: "Risk Severity"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_severity ;;
    description: "Risk Reporting Project Risk Severity (customfield_10283)"
  }

  dimension: rr_risk_probability {
    type: string
    label: "Risk Probability"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_probability ;;
    description: "Risk Reporting Project Risk Probability (customfield_11356)"
  }

  dimension: rr_actions_taken_to_remedy {
    type: string
    label: "Have actions been taken to remedy the risk?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_actions_taken_to_remedy ;;
    description: "Risk Reporting Project Action taken to Remedy (customfield_10303)"
  }

  dimension: rr_describe_actions_taken {
    type: string
    label: "Please describe what actions have been taken"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_describe_actions_taken ;;
    description: "Risk Reporting Project Describe Action taken (customfield_10304)"
  }

  dimension: rr_describe_planned_actions {
    type: string
    label: "Please describe any planned actions to be taken"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_describe_planned_actions ;;
    description: "Risk Reporting Project Described Planned Action (customfield_10305)"
  }

  dimension: rr_risk_manager_name {
    type: string
    label: "Risk Manager Name"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_manager_name ;;
    description: "Risk Reporting Project Risk Manager (customfield_12479)"

  }

  dimension: rr_risk_owner_name {
    type: string
    label: "Risk Owner Name"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_owner_name ;;
    description: "Risk Reporting Project Risk Owner (customfield_12478)"
  }

  dimension: rr_mass_terminations {
    type: string
    label: "Risk - mass termination"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_mass_terminations ;;
    description: "Risk Reporting Project Mass Terminations (customfield_12436)"
  }

  dimension: rr_risk_type {
    type: string
    label: "Risk Type"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_type ;;
    description: "Risk Reporting Project Risk Type (customfield_10282)"

  }

  dimension: rr_product_area {
    type: string
    label: "Risk Product Area"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_product_area ;;
    description: "Risk Reporting Project Risk Product Area (customfield_10204)"
  }

  dimension: rr_team {
    type: string
    label: "N2 Team"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_team ;;
    description: "Risk Reporting Project Risk Team (customfield_12655)"
  }

  dimension: rr_slack_channel {
    type: string
    label: "Risk Slack Channel"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_slack_channel ;;
    description: "Risk Reporting Project Risk Slack Channel (customfield_11088)"
  }

  dimension: rr_due_date {
    type: date
    label: "Risk Due Date"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_due_date ;;
    description: "RR Project: Risk Due Date  -
                  Source: JIRA customfield_10767 -
                  Business Owner: Jaafar Al Tell"
  }

    dimension: customfield_13563_rr_proposed_due_date {
    type: date
    label: "Proposed Due Date"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_13563_rr_proposed_due_date ;;
    description: "RR Project: Proposed Due Date  -
                  Source: JIRA customfield_13563 -
                  Business Owner: matthew.simko@deel.com"
  }

  dimension: customfield_24006_event_taxonomy_l1 {
    type: string
    label: "Event Taxonomy (L1)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24006_event_taxonomy_l1 ;;
    description: "RR Project: Event Taxonomy (L1) -
                label: Event Taxonomy (L1) -
                Source: JIRA  -custcustomfield_24007 -
                Business Owner: matthew.simko@deel.com.`"
  }

  dimension: customfield_24007_event_taxonomy_l2 {
    type: string
    label: "Event Taxonomy (L2)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24007_event_taxonomy_l2 ;;
    description: "RR Project: Event Taxonomy (L2) -
                label: Event Taxonomy (L2) -
                Source: JIRA  -custcustomfield_24007 -
                Business Owner: matthew.simko@deel.com.`"
  }

  dimension: customfield_24008_cause_taxonomy_l1 {
    type: string
    label: "Cause Taxonomy (L1)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24008_cause_taxonomy_l1 ;;
    description: "RR Project: Cause Taxonomy (L1) -
                `label: Cause Taxonomy (L1) -
                Source: JIRA  -customfield_24009 -
                Business Owner: matthew.simko@deel.com.`"
  }

  dimension: customfield_24009_cause_taxonomy_l2 {
    type: string
    label: "Cause Taxonomy (L2)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24009_cause_taxonomy_l2 ;;
    description: "RR Project: Cause Taxonomy (L2) -
                `label: Cause Taxonomy (L2) -
                Source: JIRA  -customfield_24009 -
                Business Owner: matthew.simko@deel.com.`"
  }

  dimension: customfield_24010_impact_taxonomy_l1 {
    type: string
    label: "Impact Taxonomy (L1)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24010_impact_taxonomy_l1 ;;
    description: "RR Project: Impact Taxonomy (L1) -
                label: Impact Taxonomy (L1) -
                Source: JIRA  -customfield_24010 -
                Business Owner: matthew.simko@deel.com."
  }

  dimension: customfield_24011_impact_taxonony_l2 {
    type: string
    label: "Impact Taxonomy (L2)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24011_impact_taxonony_l2 ;;
    description: "RR Project: Impact Taxonomy (L2) -
                label: Impact Taxonomy (L2) -
                Source: JIRA  -customfield_24011 -
                Business Owner: matthew.simko@deel.com."
  }

  dimension: customfield_24336_which_events_best_represent_this_risk {
    type: string
    label: "Which of these events best represent this risk?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24336_which_events_best_represent_this_risk ;;
    description: "RR Project: Which of these events best represent this risk? -
                  Source: JIRA customfield_24336 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24337_how_many_workers_affected_payroll {
    type: string
    label: "How many workers are affected (Payroll)?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24337_how_many_workers_affected_payroll ;;
    description: "RR Project: How many workers are affected (Payroll)? -
                  Source: JIRA customfield_24337 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24338_how_this_risk_impact_operations {
    type: string
    label: "How does this risk impact operations, product?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24338_how_this_risk_impact_operations ;;
    description: "RR Project: How does this risk impact operations, product? -
                  Source: JIRA customfield_24338 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24339_potential_impact_of_this_risk {
    type: string
    label: "What is the potential impact of this risk, considering direct costs (e.g., financial fines) and indirect costs (e.g. client dissatisfaction, reputational damage)?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24339_potential_impact_of_this_risk ;;
    description: "RR Project: Potential impact of this risk -
                  Source: JIRA customfield_24339 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24340_could_legal_audit_lead_to_penalties {
    type: string
    label: "Could this legal audit risk lead to financial penalties or regulatory fines?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24340_could_legal_audit_lead_to_penalties ;;
    description: "RR Project: Legal audit penalties -
                  Source: JIRA customfield_24340 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24341_legal_audit_affect_our_brand {
    type: string
    label: "How could this legal audit risk affect our brand externally (incl. client perception)?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24341_legal_audit_affect_our_brand ;;
    description: "RR Project: Legal audit brand impact -
                  Source: JIRA customfield_24341 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24342_scope_of_legal_audit {
    type: string
    label: "What is the scope of this legal audit in terms of size and coverage?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24342_scope_of_legal_audit ;;
    description: "RR Project: Scope of legal audit -
                  Source: JIRA customfield_24342 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24343_identify_impact {
    type: string
    label: "Identify the Operational / Product Impact"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24343_identify_impact ;;
    description: "RR Project: Identify impact -
                  Source: JIRA customfield_24343 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24344_how_many_workers_affected_data {
    type: string
    label: "How many workers are affected (Data Breach)?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24344_how_many_workers_affected_data ;;
    description: "RR Project: How many workers are affected (Data Breach)? -
                  Source: JIRA customfield_24344 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24345_what_data_was_exposed {
    type: string
    label: "What type of data has been exposed or accessed?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24345_what_data_was_exposed ;;
    description: "RR Project: Data exposed -
                  Source: JIRA customfield_24345 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24346_how_affect_brand_externally {
    type: string
    label: "How could this affect our brand externally?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24346_how_affect_brand_externally ;;
    description: "RR Project: External brand effect -
                  Source: JIRA customfield_24346 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24347_data_breach_consequences {
    type: string
    label: "Could this data breach lead to legal or regulatory consequences?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24347_data_breach_consequences ;;
    description: "RR Project: Data breach consequences -
                  Source: JIRA customfield_24347 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24348_how_many_users_impacted {
    type: string
    label: "How many users, workers, or clients are impacted?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24348_how_many_users_impacted ;;
    description: "RR Project: Users impacted -
                  Source: JIRA customfield_24348 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24349_nature_of_the_activity {
    type: string
    label: "Nature of the activity?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24349_nature_of_the_activity ;;
    description: "RR Project: Nature of activity -
                  Source: JIRA customfield_24349 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24350_financial_impact {
    type: string
    label: "Business / Financial Impact?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24350_financial_impact ;;
    description: "RR Project: Financial impact -
                  Source: JIRA customfield_24350 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24351_how_many_workers_impacted {
    type: string
    label: "How many workers are impacted by this risk?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24351_how_many_workers_impacted ;;
    description: "RR Project: Workers impacted -
                  Source: JIRA customfield_24351 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24352_financial_losses {
    type: string
    label: "Could this risk result in financial losses, extra costs, or legal/compliance issues?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24352_financial_losses ;;
    description: "RR Project: Financial losses -
                  Source: JIRA customfield_24352 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24353_disrupt_operations {
    type: string
    label: "Could this risk disrupt operations or product/service delivery?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24353_disrupt_operations ;;
    description: "RR Project: Disrupt operations -
                  Source: JIRA customfield_24353 -
                  Business Owner: matthew.simko@deel.com"
  }

dimension: customfield_24354_damage_reputation {
    type: string
    label: "Could this risk affect clients, customer satisfaction, or damage reputation/public perception?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_24354_damage_reputation ;;
    description: "RR Project: Damage reputation -
                  Source: JIRA customfield_24354 -
                  Business Owner: matthew.simko@deel.com"
  }

  dimension: rr_number_of_due_date_extensions {
    type: string
    label: "Number of Due Date Extensions"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_number_of_due_date_extensions ;;
    description: "RR Project: Number of Due Date Extensions  -
                  Source: JIRA customfield_13678 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: rr_score_accuracy {
    type: string
    label: "Risk Score Accuracy"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_score_accuracy ;;
    description: "RR Project: Risk Score Accuracy  -
                  Source: JIRA customfield_13921 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: rr_quality_of_context {
    type: string
    label: "Quality of Context Provided on Risk"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_quality_of_context ;;
    description: "RR Project: Quality of Context Provided on Risk  -
                  Source: JIRA customfield_13922 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: customfield_14922_risk_mitigation_summary {
    type: string
    label: "Risk Mitigation Summary"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_14922_risk_mitigation_summary ;;
    description: "RR Project: Risk Mitigation Summary -
                label: Risk Mitigation Summary -
                Source: JIRA  -customfield_14922 -
                Business Owner: Jaafar Al Tell."
  }

  dimension: trend_analysis_category {
    type: string
    label: "Trend analysis category"
    group_label: "Risk Reporting"
    sql: ${TABLE}.trend_analysis_category ;;
    description: "RR Project: Trend analysis category  -
    Source: JIRA customfield_14450 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: customfield_15964_trend_analysis_category_tech {
    type: string
    label: "Trend analysis category [tech]"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_15964_trend_analysis_category_tech ;;
    description: "RR Project: Trend analysis category [tech]  -
    Source: JIRA customfield_15964 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: customfield_16614_trend_analysis_category_checkboxes {
    type: string
    label: "Trend analysis category checkboxes"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_16614_trend_analysis_category_checkboxes ;;
    description: "RR Project: Trend analysis category checkboxes-
    label: Trend analysis category checkboxes-
    Source: JIRA  -customfield_16614 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: customfield_16615_trend_analysis_category_dropdown {
    type: string
    label: "Trend analysis category dropdown"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_16615_trend_analysis_category_dropdown ;;
    description: "RR Project: Trend analysis category dropdown-
    label: Trend analysis category dropdown-
    Source: JIRA  -customfield_16615 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: customfield_20673_risk_term {
    type: string
    label: "Risk Term"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_20673_risk_term ;;
    description: "RR Project: Risk Term-
    label: Risk Term-
    Source: JIRA  -customfield_20673 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: customfield_18299_risk_category {
    type: string
    label: "Risk Category"
    group_label: "Risk Reporting"
    sql: ${TABLE}.customfield_18299_risk_category ;;
    description: "RR Project: Risk Category-
    label: Risk Category-
    Source: JIRA  -customfield_18299 -
    Business Owner: Jaafar Al Tell."
  }

################################
#  PRODUCT FEEDBACK DIMENSIONS  #
################################

  dimension: pf_client {
    type: string
    label: "Client"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client ;;
    description: "PF Project: Client  -
                  Source: JIRA customfield_12721 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_client_admin_link {
    type: string
    label: "Client Admin Link"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client_admin_link ;;
    description: "PF Project: Client Admin Link  -
                  Source: JIRA customfield_12862 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_client_tier {
    type: string
    label: "Client Tier"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client_tier ;;
    description: "PF Project: Client Tier  -
                  Source: JIRA customfield_12722 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_client_arr {
    type: string
    label: "Client ARR"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client_arr ;;
    description: "POST Project: Client ARR  -
                  Source: JIRA customfield_12864 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_churn_risk_score {
    type: string
    label: "Churn Risk Score"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_churn_risk_score ;;
    description: "PF Project: Churn Risk Score  -
                  Source: JIRA customfield_12730 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_churn_risk_justification {
    type: string
    label: "Churn Risk Justification"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_churn_risk_justification ;;
    description: "PF Project: Churn Risk Justification  -
                  Source: JIRA customfield_12731 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_description {
    type: string
    label: "Description"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_description ;;
    description: "PF Project: Description  -
                  Source: JIRA description -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_desired_solution {
    type: string
    label: "Desired Solution"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_desired_solution ;;
    description: "PF Project: Desired Solution  -
                  Source: JIRA customfield_12726 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_csm_priority_score {
    type: string
    label: "CSM Priority Score"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_csm_priority_score ;;
    description: "PF Project: Priority Score  -
                  Source: JIRA customfield_12725 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_csm_priority_justification {
    type: string
    label: "CSM Priority Justification"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_csm_priority_justification ;;
    description: "PF Project: CSM Priority Justification  -
                  Source: JIRA customfield_12727 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_product_vertical {
    type: string
    label: "Product Vertical"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_vertical ;;
    description: "PF Project: Product Vertical  -
                  Source: JIRA customfield_12732& customfield_14682 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_business_unit {
    type: string
    label: "Business Unit"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_business_unit ;;
    description: "PF Project: Business Unit  -
                  Source: JIRA customfield_12733 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_feature_location {
    type: string
    label: "Feature location/page/link"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_feature_location ;;
    description: "PF Project: Feature Location  -
                  Source: JIRA customfield_12734 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_possible_disadvantages {
    type: string
    label: "Possible Disadvantages"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_possible_disadvantages ;;
    description: "PF Project: Possible Disadvantages  -
                  Source: JIRA customfield_12735 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_jira_zd_link {
    type: string
    label: "JIRA/ZD/Slack/Loom link"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_jira_zd_link ;;
    description: "PF Project: Jira or Zendesk Link  -
                  Source: JIRA customfield_12737 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_growth_opp {
    type: string
    label: "Growth opportunity"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_growth_opp ;;
    description: "PF Project: Growth Opportunity  -
                  Source: JIRA customfield_12738 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension_group: pf_due_date {
    type: time
    timeframes: [
        raw,
        time,
        hour,
        hour_of_day,
        date,
        day_of_week,
        week,
        month,
        quarter,
        year
    ]
    label: "Due Date"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_due_date ;;
    description: "PF Project: Due Date  -
                  Source: JIRA duedate -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: is_pf_accepted {
    type: yesno
    label: "Is PF Accepted?"
    group_label: "Product Feedback"
    sql: ${TABLE}.is_pf_accepted ;;
    description: "Product Feedback Project: Is PF Accepted? -
    label: Is PF Accepted? -
    Source: Custom Dimensions - All tickets ever on 'On the roadmap' Status with PF Due Date not later than today.
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension_group: pf_timestamp {
    type: time
    timeframes: [
        raw,
        time,
        hour,
        hour_of_day,
        date,
        day_of_week,
        week,
        month,
        quarter,
        year
    ]
    label: "Timestamp"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_timestamp ;;
    description: "PF Project: Timestamp  -
                  Source: JIRA customfield_12894 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_product_roadmap_candidate_for {
    type: string
    label: "Product Roadmap Candidate For"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_roadmap_candidate_for ;;
    description: "Product Feedback Project: Product roadmap candidate for -
                  label: Product roadmap candidate for -
                  Source: JIRA  -customfield_14481 -
                  Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pf_product_category {
    type: string
    label: "Product Category"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_category ;;
    description: "PF Project: Product Category  -
                  Source: JIRA customfield_12729 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_reporter_team {
    type: string
    label: "Reporter Team"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_reporter_team ;;
    description: "PF Project: Reporter Team  -
                  Source: JIRA customfield_12915 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: pf_product_team {
    type: string
    label: "Product Team"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_team ;;
    description: "PF Project: Product Team  -
                  Source: JIRA coalesce customfield_12773 + customfield_14681 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: pf_closed_lost_deal_link {
    type: string
    label: "Closed lost deal link (PF)"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_closed_lost_deal_link ;;
    description: "PF Project: Closed lost deal link (PF)  -
                  Source: JIRA customfield_14058 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: pf_product_category_per_pm {
    type: string
    label: "Category per PM"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_category_per_pm ;;
    description: "Product Feedback Project: Category per PM -
    label: Category per PM -
    Source: JIRA  -customfield_14008 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pf_product_subcategory_per_pm {
    type: string
    label: "Sub-category per PM"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_subcategory_per_pm ;;
    description: "Product Feedback Project: Sub-category per PM -
    label: Sub-category per PM -
    Source: JIRA  -customfield_14009 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pf_exception_triggered {
    type: string
    label: "PF Exception triggered"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_exception_triggered ;;
    description: "Product Feedback Project: PF Exception triggered -
    label: PF Exception triggered -
    Source: JIRA  -customfield_14672 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pf_impact_calculation {
    type: string
    label: "Impact Calculation"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_impact_calculation ;;
    description: "Product Feedback Project: Impact Calculation-
    label: Impact Calculation -
    Source: JIRA  -customfield_14673 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pf_cumulative_arr {
    type: number
    label: "Cumulative ARR (from all linked PF tickets)"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_cumulative_arr ;;
    description: "Product Feedback Project: Cumulative ARR (from all linked PF tickets)-
    label: Cumulative ARR (from all linked PF tickets) -
    Source: JIRA  -customfield_12865 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_14652_pf_declining_reason {
    type: string
    label: "PF Declining Reason "
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_14652_pf_declining_reason ;;
    description: "Product Feedback Project: PF Declining Reason -
    label: PF Declining Reason -
    Source: JIRA  -customfield_14652 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_12995_current_workaround {
    type: string
    label: "Current workaround/solution"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_12995_current_workaround ;;
    description: "Product Feedback Project: Current workaround/solution -
    label: Current workaround/solution -
    Source: JIRA  -customfield_12995 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15127_count_votes {
    type: number
    label: "Count Votes "
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15127_count_votes ;;
    description: "Product Feedback Project: Count Votes -
    label: Count Votes -
    Source: JIRA  -customfield_15127 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15690_cumulative_count_of_votes {
    type: number
    label: "Cumulative Count of Votes"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15690_cumulative_count_of_votes ;;
    description: "Product Feedback Project: Cumulative Count of Votes -
    label: Cumulative Count of Votes -
    Source: JIRA  -customfield_15690 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_14117_voters {
    type: string
    label: "List of Voters"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_14117_voters ;;
    description: "Product Feedback Project: List of Voters -
        label: List of Voters -
        Source: JIRA  -customfield_14117 -
        Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_14117_voters_departments {
    type: string
    label: "List of Voters Departments"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_14117_voters_departments ;;
    description: "Product Feedback Project: List of Voters Departments -
        label: List of Voters Departments -
        Source: JIRA  -customfield_14117 users Departments -
        Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_12811_supporting_link {
    type: string
    label: "Supporting Link"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_12811_supporting_link ;;
    description: "Product Feedback Project: Supporting Link-
        label: Supporting Link -
        Source: JIRA  -customfield_12811 -
        Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15921_is_revenue_at_risk {
    type: yesno
    label: "Is Revenue At Risk?"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15921_is_revenue_at_risk ;;
    description: "Product Feedback: Revenue at risk -
    label: is Revenue at risk? -
    Source: JIRA - customfield_15921 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15922_is_the_order_form_signed {
    type: yesno
    label: "Is the Order Form signed?"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15922_is_the_order_form_signed ;;
    description: "Product Feedback: Is the Order Form signed? -
    label: Is the Order Form signed? -
    Source: JIRA - customfield_15922 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_14447_is_client_in_onboarding {
    type: yesno
    label: "Is Client in Onboarding?"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_14447_is_client_in_onboarding ;;
    description: "POST Project:  -
    label: Is the Client in Onboarding? -
    Source: JIRA  -customfield_14447-
    Business Owner: jaafar.altell@deel.com"
  }

  dimension: customfield_16746_onboarding_success_plan_name {
    type: string
    label: "Onboarding - Success Plan Name"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16746_onboarding_success_plan_name ;;
    description: "POST Project: - Success plan name associated with the onboarding process
    label: Onboarding - Success Plan Name.
    Source: JIRA - customfield_16746 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16747_onboarding_success_plan_type {
    type: string
    label: "Onboarding - Success Plan Type"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16747_onboarding_success_plan_type ;;
    description: "POST Project: - Type of success plan associated with the onboarding process
    label: Onboarding - Success Plan Type.
    Source: JIRA - customfield_16747 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16749_onboarding_old_go_live_date {
    type: date
    label: "Onboarding - Old Go-live date"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16749_onboarding_old_go_live_date ;;
    description: "POST Project: - Original go-live date planned for onboarding
    label: Onboarding - Old Go-live date.
    Source: JIRA - customfield_16749 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16750_onboarding_new_go_live_date {
    type: date
    label: " Onboarding - New Go-live date"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16750_onboarding_new_go_live_date ;;
    description: "POST Project: - New go-live date after onboarding adjustments
    label: Onboarding - New Go-live date.
    Source: JIRA - customfield_16750 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_18154_sla_due_date {
    type: date
    label: " SLA Due date"
    sql: ${TABLE}.customfield_18154_sla_due_date ;;
    description: "ODF Project:  -
    label: SLA DUE Date.
    Source: JIRA customfield_18154 -
    Business Owner: federica.vincenzi@deel.com"
  }

  dimension: customfield_16779_onboarding_delay_summary {
    type: string
    label: "Onboarding - Delay Summary"
    group_label: "Issue Log"
    sql: ${TABLE}.customfield_16779_onboarding_delay_summary ;;
    description: "POST Project: - Summary of delays encountered during onboarding
    label: Delay Summary.
    Source: JIRA - customfield_16779 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16780_onboarding_is_delay_category_confirmed {
    type: yesno
    label: "Onboarding - Delay Category Confirmed?"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16780_onboarding_is_delay_category_confirmed = 'Yes';;
    description: "POST Project: - Confirmation status of the delay category in onboarding
    label: Delay Category Confirmed?.
    Source: JIRA - customfield_16780 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16781_onboarding_is_delay_preventable_by_obm {
    type: yesno
    label: "Onboarding - Delay Preventable by OBM?"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16781_onboarding_is_delay_preventable_by_obm = 'Yes';;
    description: "POST Project: - Indicates if the delay could have been prevented by the OBM
    label: Delay Preventable by OBM?.
    Source: JIRA - customfield_16781 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16782_onboarding_delay_preventable_clarification {
    type: string
    label: "Onboarding - Delay Preventable clarification"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16782_onboarding_delay_preventable_clarification ;;
    description: "POST Project: - Clarification on the preventability of the delay
    label: Delay Preventable clarification .
    Source: JIRA - customfield_16782 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16783_link_to_onboarding_escalation {
    type: string
    label: "Onboarding - Link to Onboarding Escalation"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16783_link_to_onboarding_escalation ;;
    description: "POST Project:  -
    label: Link associated to the onboarding escalation.
    Source: JIRA  -customfield_16783-
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16784_onboarding_escalation_qa_final_score {
    type: string
    label: "Onboarding - Escalation QA Final Score"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16784_onboarding_escalation_qa_final_score ;;
    description: "POST Project:  -
    label: Score associated to the onboarding escalation QA.
    Source: JIRA  -customfield_16784-
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16846_16748_onboarding_delay_category {
    type: string
    label: "Onboarding - Delay Category"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16846_16748_onboarding_delay_category ;;
    description: "POST Project: - Category for the delay associated with onboarding
    label: Delay Category.
    Source: JIRA - customfield_16748 & 16846 -
    Business Owner: marina.lima@deel.comm"
  }

  dimension: customfield_16812_onboarding_timeline_update_type {
    type: string
    label: "Onboarding - Timeline Update Type"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16812_onboarding_timeline_update_type ;;
    description: "POST Project: -  Onboarding - Timeline Update Type
    label:Onboarding - Timeline Update Typey.
    Source: JIRA - customfield_16812 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_14897_product_vertical_system {
    type: string
    label: "Product vertical (system)"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.customfield_14897_product_vertical_system ;;
    description: "POST Project: -  Product vertical (system)
    label: Product vertical (system).
    Source: JIRA - customfield_14897 -
    Business Owner: jakub.lupa@deel.com"
  }

  dimension: customfield_21069_root_cause {
    type: string
    label: "Onboarding - Root Cause"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_21069_root_cause ;;
    description: "POST Project: -  Root Cause
    label: Onboarding -Root Cause
    Source: JIRA - customfield_21069 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_21071_solution_category {
    type: string
    label: "Onboarding - Solution Category"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_21071_solution_category ;;
    description: "POST Project: -  Solution Category
    label: Onboarding - Solution Category
    Source: JIRA - customfield_21071_ -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_21072_proposed_improvements {
    type: string
    label: "Onboarding - Proposed Improvements"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_21072_proposed_improvements ;;
    description: "POST Project: -  Proposed Improvements
    label:  Onboarding - Proposed Improvements
    Source: JIRA - customfield_21072 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_16944_onboarding_escalations_category {
    type: string
    label: "Onboarding - Escalations Category"
    group_label: "Issue Log - Onboarding"
    sql: ${TABLE}.customfield_16944_onboarding_escalations_category ;;
    description: "POST Project: -  Escalation category for issues in onboarding
    label: Onboarding - Escalations Category.
    Source: JIRA - customfield_16944 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15923_of_revenue_at_risk_amount {
    type: number
    label: "Order Form (OF) Revenue at Risk in USD $"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15923_of_revenue_at_risk_amount ;;
    description: "Product Feedback: Order Form (OF) Revenue at Risk in USD $ -
    label: Order Form (OF) Revenue at Risk in USD $ -
    Source: JIRA - customfield_15923 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15924_od_revenue_at_risk_due_date {
    type: date
    label: "Onboarding Date/Revenue at Risk Due Date"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15924_od_revenue_at_risk_due_date ;;
    description: "Product Feedback: Onboarding Date/Revenue at Risk Due Date -
    label: Onboarding Date/Revenue at Risk Due Date -
    Source: JIRA - customfield_15924 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15925_pg_causing_revenue_at_risk {
    type: string
    label: "Product Gap Causing Revenue at Risk"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15925_pg_causing_revenue_at_risk ;;
    description: "Product Feedback: Product Gap Causing Revenue at Risk -
    label: Product Gap Causing Revenue at Risk -
    Source: JIRA - customfield_15925 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15954_cal_revenue_at_risk {
    type: string
    label: "Revenue at Risk Cal"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15954_cal_revenue_at_risk ;;
    description: "Product Feedback: Revenue at Risk Cal -
    label: Revenue at Risk Cal -
    Source: JIRA - customfield_15954 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15955_status_revenue_at_risk {
    type: string
    label: "Revenue at Risk Status"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15955_status_revenue_at_risk ;;
    description: "Product Feedback: Revenue at Risk Status -
    label: Revenue at Risk Status -
    Source: JIRA - customfield_15955 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_23249_do_you_know_pf_owner {
    type: string
    label: "Which Product Feature or Product team your feedback belongs?"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_23249_do_you_know_pf_owner ;;
    description: "Product Feedback: Do you know which Product Feature or Product team your feedback belongs? -
    label: Do you know which Product Feature or Product team your feedback belongs? -
    Source: JIRA - customfield_23249 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_19254_success_plan_gsid {
    type: string
    label: "Success Plan GSID"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_19254_success_plan_gsid ;;
    description: "Product Feedback: Success Plan GSID -
    label: Success Plan GSID -
    Source: JIRA - customfield_19254 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_15990_is_revenue_at_risk_feedback_or_escalation {
    type: string
    label: "Revenue at Risk Feedback or Escalation?"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_15990_is_revenue_at_risk_feedback_or_escalation ;;
    description: "Product Feedback: Is this a Revenue at Risk Feedback or Escalation to Re-assess the Feedback? -
    label: Revenue at Risk Feedback or Escalation? -
    Source: JIRA - customfield_15990 -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: pf_times_duedate_updated {
    type: number
    label: "Total Times Due Date was Updated"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_times_duedate_updated ;;
    description: "Product Feedback Project: Total Times Due Date was Updated -
    label: Total Times Due Date was Updated -
    Source: Custom Calculation to get how many times the field value was updated -
    Business Owner: mihir.vibhu@deel.com."
  }

  dimension: customfield_14780_count_assignee_change {
    type: number
    label: "Count Assignee change"
    group_label: "Product Feedback"
    sql: ${TABLE}.customfield_14780_count_assignee_change ;;
    description: "Product Feedback Project: Count Assignee change -
    label: Count Assignee change -
    Source: JIRA - customfield_14780_count_assignee_change -
    Business Owner: mihir.vibhu@deel.com."
  }

################################
#  OPS FEEDBACK DIMENSIONS  #
################################

  dimension: opsf_business_unit {
    type: string
    label: "Business Unit/Functional Team"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_business_unit ;;
    description: "POST Project: Business Unit  -
                  Source: JIRA customfield_12814 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_churn_risk_score {
    type: string
    label: "Churn Risk Score"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_churn_risk_score ;;
    description: "POST Project: Churn Risk Score  -
                  Source: JIRA customfield_12817 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_type_of_issue {
    type: string
    label: "Type of Issue"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_type_of_issue ;;
    description: "POST Project: Type of Issue  -
                  Source: JIRA customfield_12890 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_issue_manager {
    type: string
    label: "Issue Manager"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_issue_manager ;;
    description: "POST Project: Issue Manager  -
                  Source: JIRA customfield_12918 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_issue_owner {
    type: string
    label: "Issue Owner"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_issue_owner ;;
    description: "POST Project: Issue Owner  -
                  Source: JIRA customfield_12917 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_program {
    type: string
    label: "Program"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_program ;;
    description: "POST Project: Program  -
                  Source: JIRA customfield_12921 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_client_name {
    type: string
    label: "Client Name"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_client_name ;;
    description: "POST Project: Client Name  -
    Source: JIRA customfield_10577 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_customer_email {
    type: string
    label: "Customer Email"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_customer_email ;;
    description: "POST Project: Customer Email  -
    Source: JIRA customfield_12993 -
    Business Owner: matthew.simko@deel.com"
  }

  dimension: opsf_client_segment {
    type: string
    label: "Client Segment"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_client_segment ;;
    description: "POST Project: Client Segment  -
    Source: JIRA customfield_13699 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_issue_category {
    type: string
    label: "Issue Category"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_issue_category ;;
    description: "POST Project: Issue Category  -
    Source: JIRA customfield_13167 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_arr {
    type: number
    label: "ARR"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_arr ;;
    description: "POST Project: ARR  -
    Source: JIRA customfield_12196 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_org_id {
    type: number
    label: "Org ID"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_org_id ;;
    description: "POST Project: Org ID  -
    Source: JIRA customfield_12837 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_admin_org_link {
    type: string
    label: "Admin Organization Link"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_admin_org_link ;;
    description: "POST Project: Admin Organization Link  -
    Source: JIRA customfield_12869 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_account_owner_manager {
    type: string
    label: "Account Owner/Manager"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_account_owner_manager ;;
    description: "POST Project: Account Owner/Manager  -
    Source: JIRA customfield_13706 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_vitally_note_link {
    type: string
    label: "Vitally Note Link"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_vitally_note_link ;;
    description: "POST Project: Vitally Note Link  -
    Source: JIRA customfield_13708 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_escalation_outcome {
    type: string
    label: "Escalation Outcome"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_escalation_outcome ;;
    description: "POST Project: Escalation Outcome  -
    Source: JIRA customfield_13753 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_employee_full_name {
    type: string
    label: "Employee Full Name"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_employee_full_name ;;
    description: "POST Project: Employee Full Name  -
    Source: JIRA customfield_10513 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_driver {
    type: string
    label: "Driver"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_driver ;;
    description: "POST Project: Driver  -
    Source: JIRA customfield_14167 -
    Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_has_deel_credits_applied {
    type: yesno
    label: "Has Deel Credits Applied?"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_has_deel_credits_applied = 'Yes';;
    description: "POST Project: Has Deel Credits Applied?  -
    Source: JIRA customfield_14540 -
    Business Owner: georgi.tomov@deel.com"
  }

  dimension: opsf_deel_credits_amount {
    type: number
    label: "Deel Credits Amount in $"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_deel_credits_amount ;;
    description: "POST Project: Deel Credits Amount in $  -
    Source: JIRA customfield_14541 -
    Business Owner: georgi.tomov@deel.com"
  }

  dimension: customfield_15156_operational_feedback_type {
    type: string
    label: "Operational Feedback Type"
    group_label: "Issue Log"
    sql: ${TABLE}.customfield_15156_operational_feedback_type ;;
    description: "Service Desk:  Select the type of Operational Feedback  -
    Source: JIRA  - customfield_15156 -
    Business Owner: marina.lima@deel.com."
  }

  dimension: is_case_remediated {
    type: string
    label: "R&C case remediated?"
    group_label: "Issue Log"
    sql: ${TABLE}.is_case_remediated ;;
    description: "POST OPS Feedback Project: R&C case remediated?-
      label: R&C case remediated? -
      Source: JIRA  -customfield_14383 -
      Business Owner: georgi.tomov@deel.com."
  }

  dimension: if_not_remediated_explanation {
    type: string
    label: "If not remediated, please explain why"
    group_label: "Issue Log"
    sql: ${TABLE}.if_not_remediated_explanation ;;
    description: "POST OPS Feedback Project: If not remediated, please explain why -
    label: If not remediated, please explain why -
    Source: JIRA  -customfield_14384 -
    Business Owner: georgi.tomov@deel.com."
  }

  dimension: is_cs_preventable {
    type: yesno
    label: "Is CS Preventable?"
    group_label: "Issue Log"
    sql: ${TABLE}.is_cs_preventable;;
    description: "POST OPS Feedback Project: Is CS Preventable? -
    label: Is CS Preventable? -
    Source: JIRA  -customfield_14620 -
    Business Owner: jaime.trope@deel.com."
  }

  dimension: client_sentiment {
    type: string
    label: "Client Sentiment"
    group_label: "Issue Log"
    sql: ${TABLE}.client_sentiment;;
    description: "POST OPS Feedback Project: Client Sentiment -
    label: Client Sentiment -
    Source: JIRA  -customfield_14622 -
    Business Owner: jaime.trope@deel.com."
  }

  dimension: steps_taken_to_mitigate {
    type: string
    label: "Steps taken to Mitigate"
    group_label: "Issue Log"
    sql: ${TABLE}.steps_taken_to_mitigate;;
    description: "POST OPS Feedback Project: Steps taken to Mitigate -
    label: Steps taken to Mitigate -
    Source: JIRA  -customfield_14622 -
    Business Owner: jaime.trope@deel.com."
  }

  dimension: was_successful_upsell_or_cross_sell {
    type: yesno
    label: "Successful upsell/cross-sell?"
    group_label: "Issue Log"
    sql: ${TABLE}.was_successful_upsell_or_cross_sell;;
    description: "POST OPS Feedback Project: Successful upsell/cross-sell? -
    label: Successful upsell/cross-sell? -
    Source: JIRA  -customfield_14916 -
    Business Owner: marina.lima@deel.com."
  }

  dimension: what_did_we_cross_sell {
    type: string
    label: "What did we cross-sell?"
    group_label: "Issue Log"
    sql: ${TABLE}.what_did_we_cross_sell;;
    description: "POST OPS Feedback Project: What did we cross-sell? -
    label: What did we cross-sell? -
    Source: JIRA  -customfield_14917 -
    Business Owner: marina.lima@deel.com."
  }

  dimension: reason_for_unsuccessful_upsell_or_cross_sell {
    type: string
    label: "Reason for unsuccessful upsell/cross-sell?"
    group_label: "Issue Log"
    sql: ${TABLE}.reason_for_unsuccessful_upsell_or_cross_sell;;
    description: "POST OPS Feedback Project: Reason for unsuccessful upsell/cross-sell? -
    label: Reason for unsuccessful upsell/cross-sell? -
    Source: JIRA  -customfield_14919 -
    Business Owner: marina.lima@deel.com."
  }

  dimension: cross_sell_arr_added {
    type: number
    label: "Cross-sell ARR added"
    group_label: "Issue Log"
    sql: ${TABLE}.cross_sell_arr_added;;
    description: "POST OPS Feedback Project: Cross-sell ARR added -
    label: Cross-sell ARR added -
    Source: JIRA  -customfield_14927 -
    Business Owner: marina.lima@deel.com."
  }

  dimension: opsf_case_summary {
    type: string
    label: "Case Summary"
    group_label: "Issue Log"
    sql: ${TABLE}.opsf_case_summary ;;
    description: "POST OPS Feedback Project: Case Summary -
    label: Case Summary -
    Source: JIRA  -customfield_14248 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_simplesat_id {
    type: string
    label: "Simplesat ID"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_simplesat_id ;;
    description: "POST Project: Simplesat ID  -
                  Source: JIRA customfield_12944 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_nps_issue_type {
    type: string
    label: "NPS Issue Type"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_issue_type ;;
    description: "POST Project: NPS Issue Type  -
                  Source: JIRA customfield_12942 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_nps_score {
    type: string
    label: "NPS Score"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_score ;;
    description: "POST Project: NPS Score  -
                  Source: JIRA customfield_12943 -
                  Business Owner: Jaafar Al Tell"

    }

  dimension: opsf_nps_status {
    type: string
    label: "NPS Status"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_status ;;
    description: "POST Project: NPS Status  -
                  Source: JIRA customfield_12948 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_nps_user_comment {
    type: string
    label: "NPS User Comment"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_user_comment ;;
    description: "POST Project: NPS User Comment  -
                  Source: JIRA customfield_12945 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_nps_user_turned_promoter {
    type: string
    label: "NPS User Turned Promoter?"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_user_turned_promoter ;;
    description: "POST OPS Feedback Project: NPS User Turned Promoter -
                  label: NPS User Turned Promoter -
                  Source: JIRA  -customfield_14242 -
                  Business Owner: Jaafar Al Tell."
  }

  dimension: is_opsf_nps_ai_response_related_to_phone_support {
    type: yesno
    label: "NPS Related to Phone Support?"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.is_opsf_nps_ai_response_related_to_phone_support = 'Y' ;;
    description: "POST OPS Feedback Project: NPS Is Related to Phone Support? -
                  label: NPS Is Related to Phone Support? -
                  Source: JIRA  -customfield_14291 -
                  Business Owner: jesuloluwa@deel.com."
  }

  dimension: opsf_nps_first_call_result {
    type: string
    label: "NPS 1st Call Result"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_first_call_result ;;
    description: "POST OPS Feedback Project: NPS 1st Call Result -
                  label: NPS 1st Call Result -
                  Source: JIRA  -customfield_14286 -
                  Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_nps_first_email_result {
    type: string
    label: "NPS 1st Email Result"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_first_email_result ;;
    description: "POST OPS Feedback Project: NPS 1st Email Result -
                  label: NPS 1st Email Result -
                  Source: JIRA  -customfield_14287 -
                  Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_nps_second_call_result {
    type: string
    label: "NPS 2nd Call Result"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.opsf_nps_second_call_result ;;
    description: "POST OPS Feedback Project: NPS 2nd Call Result -
                  label: NPS 2nd Call Result -
                  Source: JIRA  -customfield_14288 -
                  Business Owner: Jaafar Al Tell."
  }

  dimension: customfield_14572_ai_nps_case_summary {
    type: string
    label: "AI NPS Case Summary"
    group_label: "Issue Log - NPS"
    sql: ${TABLE}.customfield_14572_ai_nps_case_summary ;;
    description: "POST OPS Feedback Project: AI NPS Case Summary -
    label: AI NPS Case Summary-
    Source: JIRA  -customfield_14572 -
    Business Owner: jakub.lupa@deel.com.."
  }

  dimension: opsf_support_fast_lane_type {
    type: string
    label: "Fast Lane Type"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_type ;;
    description: "POST OPS Feedback Project: Support Fast Lane Type -
    label: Support Fast Lane Type -
    Source: JIRA  -customfield_14244 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_reason {
    type: string
    label: "Fast Lane Reason"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_reason ;;
    description: "POST OPS Feedback Project: Support Fast Lane Reason -
    label: Support Fast Lane Reason -
    Source: JIRA  -customfield_14207 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_request_type {
    type: string
    label: "Fast Lane Request Type"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_request_type ;;
    description: "POST OPS Feedback Project: Support Fast Lane Request Type -
    label: Support Fast Lane Request Type -
    Source: JIRA  -customfield_14234 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_link {
    type: string
    label: "Fast Lane Link"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_link ;;
    description: "POST OPS Feedback Project: Support Fast Lane Link -
    label: Support Fast Lane Link -
    Source: JIRA  -customfield_12842 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_customer_email {
    type: string
    label: "Fast Lane Customer Email"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_customer_email ;;
    description: "POST OPS Feedback Project: Support Fast Lane Customer Email -
    label: Support Fast Lane Customer Email -
    Source: JIRA  -customfield_10761 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_awaiting_action_from {
    type: string
    label: "Fast Lane Awaiting Action From:"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_awaiting_action_from ;;
    description: "POST OPS Feedback Project: Support Fast Lane Awaiting Action From -
    label: Support Fast Lane Customer Email -
    Source: JIRA  -customfield_14243 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_decline_reason {
    type: string
    label: "Fast Lane Decline Reason"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_decline_reason ;;
    description: "POST OPS Feedback Project: Support Fast Lane Decline Reason -
    label: Support Fast Lane Decline Reason -
    Source: JIRA  -customfield_14237 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_what_went_wrong {
    type: string
    label: "Fast Lane What went Wrong?"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_what_went_wrong ;;
    description: "POST OPS Feedback Project: Support Fast Lane What Went Wrong? -
    label: Support Fast Lane What went wrong? -
    Source: JIRA  -customfield_10978 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_support_fast_lane_rc_contributor {
    type: string
    label: "Fast Lane R&C Contributor"
    group_label: "Issue Log - Support Fast Lane"
    sql: ${TABLE}.opsf_support_fast_lane_rc_contributor ;;
    description: "POST OPS Feedback Project: Support Fast Lane R&C Contributor -
    label: Support Fast Lane R&C Contributor -
    Source: JIRA  -customfield_14236 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_gtm_fast_lane_customer_type {
    type: string
    label: "Fast Lane Customer Type"
    group_label: "Issue Log - GTM Fast Lane"
    sql: ${TABLE}.opsf_gtm_fast_lane_customer_type ;;
    description: "POST OPS Feedback Project: GTM Fast Lane Customer Type -
    label: GTM Fast Lane Customer Type -
    Source: JIRA  -customfield_14238 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_gtm_fast_lane_question_topic {
    type: string
    label: "Fast Lane Question Topic"
    group_label: "Issue Log - GTM Fast Lane"
    sql: ${TABLE}.opsf_gtm_fast_lane_question_topic ;;
    description: "POST OPS Feedback Project: GTM Fast Lane Question Topic -
    label: GTM Fast Lane Question Topic -
    Source: JIRA  -customfield_14239 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_gtm_fast_lane_salesforce_stage {
    type: string
    label: "Fast Lane Salesforce Stage"
    group_label: "Issue Log - GTM Fast Lane"
    sql: ${TABLE}.opsf_gtm_fast_lane_salesforce_stage ;;
    description: "POST OPS Feedback Project: GTM Fast Lane Salesforce Stage -
    label: GTM Fast Lane Salesforce Stage -
    Source: JIRA  -customfield_14240 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: is_question_raised_in_accordance_to_gtm_fast_lane_criteria {
    type: string
    label: "Question raised in accordance with GTM fast lane criteria?"
    group_label: "Issue Log - GTM Fast Lane"
    sql: ${TABLE}.is_question_raised_in_accordance_to_gtm_fast_lane_criteria ;;
    description: "POST Project:  -
    label: Did the requestor raise a question in accordance with the GTM fast lane criteria?
    Source: JIRA customfield_14946 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: is_answer_to_the_request_available_in_open_deel {
    type: string
    label: "Answer found in Open Deel?"
    group_label: "Issue Log - GTM Fast Lane"
    sql: ${TABLE}.is_answer_to_the_request_available_in_open_deel ;;
    description: "POST Project:  -
    label: Could the answer to the request be found within Open Deel? If yes, please add the link.
    Source: JIRA customfield_14947 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: opsf_company_trust_status_category {
    type: string
    label: "Company Trust JIRA Status Category"
    group_label: "Issue Log - Company Trust"
    sql: ${TABLE}.opsf_company_trust_status_category ;;
    description: "POST OPS Feedback Project: Company Trust JIRA Status Category -
    label: Company Trust JIRA Status Category -
    Source: JIRA  -customfield_14246 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_company_trust_customer_joined_date {
    type: date
    label: "Company Trust Customer Joined Date"
    group_label: "Issue Log - Company Trust"
    sql: ${TABLE}.opsf_company_trust_customer_joined_date ;;
    description: "POST OPS Feedback Project: Company Trust Customer Joined Date -
    label: Company Trust Customer Joined Date -
    Source: JIRA  -customfield_14247 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_company_trust_escalation_topic {
    type: string
    label: "Company Trust Escalation Topic"
    group_label: "Issue Log - Company Trust"
    sql: ${TABLE}.opsf_company_trust_escalation_topic ;;
    description: "POST OPS Feedback Project: Company Trust Escalation Topic -
    label: Company Trust Escalation Topic -
    Source: JIRA  -customfield_14249 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_company_trust_severity {
    type: string
    label: "Company Trust Severity"
    group_label: "Issue Log - Company Trust"
    sql: ${TABLE}.opsf_company_trust_severity ;;
    description: "POST OPS Feedback Project: Company Trust Severity -
    label: Company Trust Severity -
    Source: JIRA  -customfield_14250 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsf_company_trust_rating {
    type: string
    label: "Company Trust Rating"
    group_label: "Issue Log - Company Trust"
    sql: ${TABLE}.opsf_company_trust_rating ;;
    description: "POST OPS Feedback Project: Company Trust Rating -
    label: Company Trust Rating -
    Source: JIRA  -customfield_14251 -
    Business Owner: Jaafar Al Tell."
  }

  dimension: opsxqa_clear_explanation {
    type: string
    label: "Clear Explanation"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_clear_explanation ;;
    description: "POST OPS Feedback Project: OpsX QA - Clear Explanation -
    label: OpsX QA - Clear Explanation -
    Source: JIRA  -customfield_14537 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_expectations {
    type: string
    label: "Expectations"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_expectations ;;
    description: "POST OPS Feedback Project: OpsX QA - Expectations -
    label: OpsX QA - Expectations -
    Source: JIRA  -customfield_14488 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_empathy {
    type: string
    label: "Empathy"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_empathy ;;
    description: "POST OPS Feedback Project: OpsX QA - Empathy -
    label: OpsX QA - Empathy -
    Source: JIRA  -customfield_14489 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_tone_of_voice {
    type: string
    label: "Tone of Voice"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_tone_of_voice ;;
    description: "POST OPS Feedback Project: OpsX QA - Tone of Voice -
    label: OpsX QA - Tone of Voice -
    Source: JIRA  -customfield_14490 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_record_keeping {
    type: string
    label: "Record Keeping"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_record_keeping ;;
    description: "POST OPS Feedback Project: OpsX QA - Record Keeping -
    label: OpsX QA - Record Keeping -
    Source: JIRA  -customfield_14491 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_broken_process {
    type: string
    label: "Broken Process"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_broken_process ;;
    description: "POST OPS Feedback Project: OpsX QA - Broken Process -
    label: OpsX QA - Broken Process -
    Source: JIRA  -customfield_14492 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_severity_impact {
    type: number
    label: "Severity / Impact"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_severity_impact ;;
    description: "POST OPS Feedback Project: OpsX QA - Severity / Impact -
    label: OpsX QA - Severity / Impact -
    Source: JIRA  -customfield_14493 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_remedial_action_required {
    type: string
    label: "Remedial Action"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_remedial_action_required ;;
    description: "POST OPS Feedback Project: OpsX QA - Remedial Action -
    label: OpsX QA - Remedial Action -
    Source: JIRA  -customfield_14493 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_employee_profile {
    type: string
    label: "Employee Profile"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_employee_profile ;;
    description: "POST OPS Feedback Project: OpsX QA - Employee Profile -
    label: OpsX QA - Employee Profile -
    Source: JIRA  -customfield_14585 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_completed_on_time {
    type: string
    label: "Completed on time"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_completed_on_time ;;
    description: "POST OPS Feedback Project: OpsX QA - Completed on time -
    label: OpsX QA - Completed on time -
    Source: JIRA  -customfield_14586 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_activity_link {
    type: string
    label: "Activity link"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_activity_link ;;
    description: "POST OPS Feedback Project: OpsX QA - Activity link -
    label: OpsX QA - Activity link -
    Source: JIRA  -customfield_14587 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_activity_on_time {
    type: string
    label: "Activity on time"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_activity_on_time ;;
    description: "POST OPS Feedback Project: OpsX QA - Activity on time -
    label: OpsX QA - Activity on time -
    Source: JIRA  -customfield_14588 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_activity_logged {
    type: string
    label: "Activity logged"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_activity_logged ;;
    description: "POST OPS Feedback Project: OpsX QA - Activity logged -
    label: OpsX QA - Activity logged -
    Source: JIRA  -customfield_14589 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_gp_pitched {
    type: string
    label: "GP pitched"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_gp_pitched ;;
    description: "POST OPS Feedback Project: OpsX QA - GP pitched -
    label: OpsX QA - GP pitched -
    Source: JIRA  -customfield_14590 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_obm_deck_filled {
    type: string
    label: "OBM deck filled"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_obm_deck_filled ;;
    description: "POST OPS Feedback Project: OpsX QA - OBM deck filled -
    label: OpsX QA - OBM deck filled -
    Source: JIRA  -customfield_14591 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_go_live_date_admin_date {
    type: string
    label: "Go-live date + admin date"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_go_live_date_admin_date ;;
    description: "POST OPS Feedback Project: OpsX QA - Go-live date + admin date -
    label: OpsX QA - Go-live date + admin date -
    Source: JIRA  -customfield_14592 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_date_pushed_activity_logged {
    type: string
    label: "Date pushed activity logged"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_date_pushed_activity_logged ;;
    description: "POST OPS Feedback Project: OpsX QA - Date pushed activity logged -
    label: OpsX QA - Date pushed activity logged -
    Source: JIRA  -customfield_14593 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_submission_type {
    type: string
    label: "Submission Type"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_submission_type ;;
    description: "POST OPS Feedback Project: OpsX QA - Submission Type -
    label: OpsX QA - Submission Type -
    Source: JIRA  -customfield_14608 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_free_form_question {
    type: string
    label: "Free Form Question"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_free_form_question ;;
    description: "POST OPS Feedback Project: OpsX QA - Free Form Question -
    label: OpsX QA - Free Form Question -
    Source: JIRA  -customfield_11187 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_score {
    type: number
    label: "Score"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_score ;;
    value_format_name: percent_1
    description: "POST OPS Feedback Project: OpsX QA - Score -
    label: OpsX QA - Score -
    Source: JIRA  -customfield_14699 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_client_id {
    type: number
    label: "Client ID"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_score ;;
    description: "POST OPS Feedback Project: OpsX QA - Client ID -
    label: OpsX QA - Client ID -
    Source: JIRA  -customfield_14617 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: opsxqa_employee_id {
    type: number
    label: "Employee ID"
    group_label: "Issue Log - OpsX QA"
    sql: ${TABLE}.opsxqa_score ;;
    description: "POST OPS Feedback Project: OpsX QA - Employee ID -
    label: OpsX QA - Employee ID -
    Source: JIRA  -customfield_14618 -
    Business Owner: erica.hoffman@deel.com."
  }

  dimension: customfield_15068_status {
    type: string
    label: "Custom Status"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15068_status ;;
    description: "OILPE Project: Custom Status -
    label: Custom Status
    Source: JIRA customfield_15068 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15069_poc {
    type: string
    label: "PoC"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15069_poc ;;
    description: "OILPE Project: PoC -
    label: PoC
    Source: JIRA customfield_15069 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15070_metric {
    type: string
    label: "Metric"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15070_metric ;;
    description: "OILPE Project: Metric -
    label: Metric Name
    Source: JIRA customfield_15070 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15072_mitigating_actions {
    type: string
    label: "Mitigating Actions"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15072_mitigating_actions ;;
    description: "OILPE Project: Mitigation Actions -
    label: Mitigation Actions
    Source: JIRA customfield_15071 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15073_metric_name {
    type: string
    label: "Metric Name"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15073_metric_name ;;
    description: "OILPE Project: Metric Name -
    label: Metric Name
    Source: JIRA customfield_15073 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15074_dashboard_link {
    type: string
    label: "Dashboard Link"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15074_dashboard_link ;;
    description: "OILPE Project: Dashboard Link -
    label: Dashboard Link
    Source: JIRA customfield_15074 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15080_issue_resolution_comment {
    type: string
    label: "Issue Resolution Comment"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15080_issue_resolution_comment ;;
    description: "OILPE Project: Issue Resolution Comment -
    label: Issue Resolution Comment
    Source: JIRA customfield_15080 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15726_competitor_escalation_outcome {
    type: string
    label: "Competitor Escalation Outcome"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15726_competitor_escalation_outcome ;;
    description: "POST Project: Competitor Escalation Outcome -
    label: Competitor Escalation Outcome
    Source: JIRA customfield_15726 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15624_contracts_products_consolidated {
    type: string
    label: "Contract(s)/Product(s) Consolidated"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15624_contracts_products_consolidated ;;
    description: "POST Project: Contract(s)/Product(s) Consolidated -
    label: Contract(s)/Product(s) Consolidated
    Source: JIRA customfield_15624 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15625_total_number_of_contracts_at_stake {
    type: number
    label: "Total Number of Contracts at Stake"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15625_total_number_of_contracts_at_stake ;;
    description: "POST Project: Total Number of Contracts at Stake -
    label: Total Number of Contracts at Stake
    Source: JIRA customfield_15625 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15626_total_arr_value_of_upsell_cross_sell {
    type: string
    label: "Total ARR Value of Upsell / Cross-Sell"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15626_total_arr_value_of_upsell_cross_sell ;;
    description: "POST Project: Total ARR Value of Upsell / Cross-Sell -
    label: Total ARR Value of Upsell / Cross-Sell
    Source: JIRA customfield_15626 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15627_follow_up_reminder_date {
    type: string
    label: "Follow-Up Reminder Date"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15627_follow_up_reminder_date ;;
    description: "POST Project: Follow-Up Reminder Date -
    label: Follow-Up Reminder Date
    Source: JIRA customfield_15627 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15628_reason_for_loss {
    type: string
    label: "Reason for Loss"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15628_reason_for_loss ;;
    description: "POST Project: Reason for Loss -
    label: Reason for Loss
    Source: JIRA customfield_15628 -
    Business Owner: marina.lima@deel.com"
  }

  dimension: customfield_15756_describe_reason_for_loss {
    type: string
    label: "If Other, please describe reason for loss here"
    group_label: "Issue Log - Performance"
    sql: ${TABLE}.customfield_15756_describe_reason_for_loss ;;
    description: "POST Project: If Other, please describe reason for loss here -
    label: If Other, please describe reason for loss here
    Source: JIRA customfield_15756 -
    Business Owner: marina.lima@deel.com"
  }



#####################################
#  Payroll Service Desk DIMENSIONS  #
#####################################
  dimension: psd_payroll_root_cause {
    type: string
    label: "Payroll Root Cause"
    group_label: "Payroll Service Desk"
    sql: ${TABLE}.psd_payroll_root_cause ;;
    description: "PSD Project: Payroll Root Cause  -
                  Source: JIRA customfield_11210 -
                  Business Owner: Roman Kowalski"
    }

  dimension: psd_initial_ticket_quality {
    type: number
    label: "Initial Ticket Quality"
    group_label: "Payroll Service Desk"
    sql: ${TABLE}.psd_initial_ticket_quality ;;
    description: "PSD Project: Initial Ticket Quality  -
                  Source: JIRA customfield_10940 -
                  Business Owner: Roman Kowalski"
  }

  dimension: psd_quality_label_reason {
    type: string
    label: "Quality label reason"
    group_label: "Payroll Service Desk"
    sql: ${TABLE}.psd_quality_label_reason ;;
    description: "PSD Project: Quality Label Reason  -
                  Source: JIRA customfield_12981 -
                  Business Owner: Roman Kowalski"
  }

  dimension: embedded_payroll_bugs_id_link {
    type: string
    label: "Embedded Payroll Bugs - Payroll ID link"
    sql: ${TABLE}.embedded_payroll_bugs_id_link ;;
    description: "OSHD Service Desk: Embedded Payroll Bugs - Payroll ID link -
    label: Embedded Payroll Bugs - Payroll ID link -
    Source: JIRA  -customfield_15031 -
    Business Owner: salome.schwarz@deel.com."
  }

  dimension: embedded_payroll_bugs_cycle_date {
    type: string
    label: "Embedded Payroll Bugs - Payroll cycle date"
    sql: ${TABLE}.embedded_payroll_bugs_cycle_date ;;
    description: "OSHD Service Desk: Embedded Payroll Bugs - Payroll cycle date -
    label: Embedded Payroll Bugs - Payroll cycle date -
    Source: JIRA  -customfield_15032 -
    Business Owner: salome.schwarz@deel.com."
  }

  dimension: embedded_payroll_tax_form {
    type: string
    label: "Embedded Payroll Bugs - Related Tax form"
    sql: ${TABLE}.embedded_payroll_tax_form ;;
    description: "OSHD Service Desk: Embedded Payroll Bugs - Related Tax form -
    label: Embedded Payroll Bugs - Related Tax form -
    Source: JIRA  -customfield_15033 -
    Business Owner: salome.schwarz@deel.com."
  }

  dimension: embedded_payroll_area {
    type: string
    label: "Embedded Payroll Area"
    sql: ${TABLE}.embedded_payroll_area ;;
    description: "OSHD Service Desk: Embedded Payroll Area -
    label: Embedded Payroll Area -
    Source: JIRA  -customfield_14649 -
    Business Owner: salome.schwarz@deel.com."
  }

  dimension: closed_disposition {
    type: string
    label: "Closed Disposition"
    sql: ${TABLE}.closed_disposition ;;
    description: "OSHD Service Desk: Closed Disposition -
    label: Closed Disposition -
    Source: JIRA  -customfield_15035 -
    Business Owner: salome.schwarz@deel.com."
  }

  dimension: customfield_19968_payroll_cycle_blocked {
    type: yesno
    label: "Payroll Cycle Blocked?"
    sql: ${TABLE}.customfield_19968_payroll_cycle_blocked ;;
    description: "OSHD Service Desk: Payroll Cycle Blocked -
    label: Payroll Cycle Blocked -
    Source: JIRA  -customfield_19968 -
    Business Owner: tal.tuchman@deel.com."
  }

  dimension: customfield_16664_deel_payroll_cycle_id {
    type: string
    label: "Deel Payroll - Cycle ID"
    sql: ${TABLE}.customfield_16664_deel_payroll_cycle_id ;;
    description: "OSHD Service Desk: Payroll Cycle ID -
    label: Deel Payroll - Cycle ID -
    Source: JIRA  -customfield_16664 -
    Business Owner: tal.tuchman@deel.com."
  }

#####################################
#  TAXOPS DIMENSIONS  #
#####################################

  dimension: customfield_10117_root_cause {
    label: "Root Cause"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_10117_root_cause ;;
    description: "TaxOps: Root Cause -
    label: TaxOps - Root Cause  -
    Source: JIRA  -customfield_10117 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17673_sub_root_cause {
    label: "Sub Root Cause"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17673_sub_root_cause ;;
    description: "TaxOps: Sub Root Cause -
    label: TaxOps - Sub Root Cause  -
    Source: JIRA  - customfield_17673 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_10905_legal_entity {
    label: "Legal Entity"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_10905_legal_entity ;;
    description: "TaxOps: Legal Entity -
    label: TaxOps - Legal Entity  -
    Source: JIRA  - customfield_10905 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_11302_complexity {
    label: "Complexity"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_11302_complexity ;;
    description: "TaxOps: Complexity -
    label: TaxOps - Complexity  -
    Source: JIRA  - customfield_11302 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_14813_legal_entity_admin_url {
    label: "Legal Entity Admin URL"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_14813_legal_entity_admin_url ;;
    description: "TaxOps: Legal Entity Admin URL -
    label: TaxOps - Legal Entity Admin URL  -
    Source: JIRA  - customfield_14813 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_16667_deel_payroll_contract_oids {
    label: "Deel Payroll Contract OIDs"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_16667_deel_payroll_contract_oids ;;
    description: "TaxOps: Deel Payroll Contract OIDs -
    label: TaxOps - Deel Payroll Contract OIDs  -
    Source: JIRA  - customfield_16667 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_16669_entity_id {
    label: "Entity ID"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_16669_entity_id ;;
    description: "TaxOps: Entity ID -
    label: TaxOps - Entity ID  -
    Source: JIRA  - customfield_16669 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17013_cycle_type {
    label: "Cycle Type"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17013_cycle_type ;;
    description: "TaxOps: Cycle Type -
    label: TaxOps - Cycle Type  -
    Source: JIRA  - customfield_17013 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17142_correction_and_amendment_type {
    label: "Correction and Amendment Type"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17142_correction_and_amendment_type ;;
    description: "TaxOps: Correction and Amendment Type -
    label: TaxOps - Correction and Amendment Type  -
    Source: JIRA  - customfield_17142 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17670_us_tax_jurisdiction {
    label: "US Tax Jurisdiction"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17670_us_tax_jurisdiction ;;
    description: "TaxOps: US Tax Jurisdiction -
    label: TaxOps - US Tax Jurisdiction  -
    Source: JIRA  - customfield_17670 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17671_taxops_pending {
    label: "TaxOps Pending"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17671_taxops_pending ;;
    description: "TaxOps: Pending -
    label: TaxOps - Pending  -
    Source: JIRA  - customfield_17671 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17672_taxops_tax_type {
    label: "Tax Type"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17672_taxops_tax_type ;;
    description: "TaxOps: Tax Type -
    label: TaxOps - Tax Type  -
    Source: JIRA  - customfield_17672 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17674_touch_point {
    label: "Touch Point"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17674_touch_point ;;
    description: "TaxOps: Touch Point -
    label: TaxOps - Touch Point  -
    Source: JIRA  - customfield_17674 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17675_what_was_missing {
    label: "What Was Missing"
    group_label: "TaxOps"
    type: string
    sql: ${TABLE}.customfield_17675_what_was_missing ;;
    description: "TaxOps: What Was Missing -
    label: TaxOps - What Was Missing  -
    Source: JIRA  - customfield_17675 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17676_access_to_reports {
    label: "Did you have access to the reports..?"
    group_label: "TaxOps"
    type: yesno
    sql: ${TABLE}.customfield_17676_access_to_reports ;;
    description: "TaxOps: Access to Reports -
    label: TaxOps - Access to Reports  -
    Source: JIRA  - customfield_17676 -
    Business Owner: mel.lentz@deel.com."
  }

  dimension: customfield_17677_access_to_tools {
    label: "Did you have access to the tools..?"
    group_label: "TaxOps"
    type: yesno
    sql: ${TABLE}.customfield_17677_access_to_tools ;;
    description: "TaxOps: Access to Tools -
    label: TaxOps - Access to Tools  -
    Source: JIRA  - customfield_17677 -
    Business Owner: mel.lentz@deel.com."
  }

#####################################
#  Long Process DIMENSIONS  #
#####################################
   dimension: manual_long_process_category{
    group_label: "OPS Long Process"
    label: "Manual Long Process Category"
    type: string
    sql: ${TABLE}.manual_long_process_category;;
    description: "Manual Selection for the long Long Processes Category
        Source: JIRA  - customfield_14438 -
        Business Owner: mateus.meneghini@deel.com."
  }

#####################################
#  Data Team DIMENSIONS  #
#####################################

  dimension: data_stakeholder_team {
    type: string
    label: "Stakeholder Team"
    group_label: "Data Team"
    sql: ${TABLE}.data_stakeholder_team ;;
    description: "Which is the stakeholder for which this tickets was created for
                  Service Desk: Data & Analytics  -
                  label: Stakeholder Team
                  Source: JIRA  -customfield_14114-
                  Business Owner: Penko Atanaschev."
  }

  dimension: customfield_10734_department_dtsd {
    type: string
    label: "Data Department"
    group_label: "Data Team"
    sql: ${TABLE}.customfield_10734_department_dtsd ;;
    description: "Service Desk: Data & Analytics  -
                    label: Data Department
                    Source: JIRA  -customfield_10734-
                    Business Owner: Penko Atanaschev."
  }

  dimension: data_action_taken {
    type: string
    label: "Action taken"
    group_label: "Data Team"
    sql: ${TABLE}.data_action_taken ;;
    description: "What was the main action/outcome that was done in this ticket
                  Service Desk: Data & Analytics  -
                  label: Actions Taken -
                  Source: JIRA  -customfield_14115-
                  Business Owner: Penko Atanaschev."
  }

  dimension: has_linked_dr_issues {
    type: yesno
    label: "Has Data Issue Linked"
    group_label: "Data Team"
    sql: ${TABLE}.has_linked_dr_issues ;;
    description: "If the epic/ticket has any Data ticket linked"
  }

  ###########################################
#  Product Customer Interview DIMENSIONS  #
###########################################


  dimension_group: pci_interview_date {
    type: time
    sql: ${TABLE}.pci_interview_date ;;
    timeframes: [
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    label: "Interview"
    group_label: "Product Customer Interview"
    description: "Product Customer Interview Project: Interview Date -
    label: Interview Date -
    Source: JIRA  -customfield_13470 -
    Business Owner: ivan.ivanko@deel.com."
  }


  dimension: pci_interview_type {
    type: string
    sql: ${TABLE}.pci_interview_type ;;
    label: "Interview Type"
    group_label: "Product Customer Interview"
    description: "Product Customer Interview Project: Interview Type -
    label: Interview Type -
    Source: JIRA  -customfield_13737 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_product_vertical {
    type: string
    label: "Product Vertical"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_product_vertical ;;
    description: "Product Customer Interview Project: Product Vertical -
    label: Product Vertical -
    Source: JIRA  -customfield_14427 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_product_team_list {
    type: string
    label: "Product Team List"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_product_team_list ;;
    description: "Product Customer Interview Project: Product Team List -
    label: Product Team List -
    Source: JIRA  -customfield_14428 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_interview_insights {
    type: string
    label: "Interview Insights"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_interview_insights ;;
    description: "Product Customer Interview Project: Interview Insights -
    label: Interview Insights -
    Source: JIRA  -customfield_13467 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_interview_recording_link {
    type: string
    label: "Interview Recording Link"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_interview_recording_link ;;
    description: "Product Customer Interview Project: Interview Recording Link -
    label: Interview Recording Link -
    Source: JIRA  -customfield_13471 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_interview_outcome {
    type: string
    label: "Interview Outcome"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_interview_outcome ;;
    description: "Product Customer Interview Project: Interview Outcome -
    label: Interview Outcome -
    Source: JIRA  -customfield_14415 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_client_name {
    type: string
    label: "Client Name"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_client_name ;;
    description: "Product Customer Interview Project: Client Name -
    label: Client Name -
    Source: JIRA  -customfield_13448 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_worker_name {
    type: string
    label: "Worker Name"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_worker_name ;;
    description: "Product Customer Interview Project: Worker Name -
    label: Worker Name -
    Source: JIRA  -customfield_13740 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_comment1 {
    type: string
    label: "Comment 1"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_comment1 ;;
    description: "Product Customer Interview Project: Comment 1 -
    label: Comment 1 -
    Source: JIRA  -customfield_14417 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_comment2 {
    type: string
    label: "Comment 2"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_comment2 ;;
    description: "Product Customer Interview Project: Comment 2 -
    label: Comment 2 -
    Source: JIRA  -customfield_14426 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_comment3 {
    type: string
    label: "Comment 3"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_comment3 ;;
    description: "Product Customer Interview Project: Comment 3 -
    label: Comment 3 -
    Source: JIRA  -customfield_14425 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_comment4 {
    type: string
    label: "Comment 4"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_comment4 ;;
    description: "Product Customer Interview Project: Comment 4 -
    label: Comment 4 -
    Source: JIRA  -customfield_14424 -
    Business Owner: ivan.ivanko@deel.com.   "
  }

  dimension: pci_comment5 {
    type: string
    label: "Comment 5"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_comment5 ;;
    description: "Product Customer Interview Project: Comment 5 -
    label: Comment 5 -
    Source: JIRA  -customfield_14423 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_url5 {
    type: string
    label: "URL 5"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_url5 ;;
    description: "Product Customer Interview Project: URL 5 -
    label: URL 5 -
    Source: JIRA  -customfield_14418 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_url4 {
    type: string
    label: "URL 4"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_url4 ;;
    description: "Product Customer Interview Project: URL 4 -
    label: URL 4 -
    Source: JIRA  -customfield_14419 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_url3 {
    type: string
    label: "URL 3"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_url3 ;;
    description: "Product Customer Interview Project: URL 3 -
    label: URL 3 -
    Source: JIRA  -customfield_14420 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_url2 {
    type: string
    label: "URL 2"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_url2 ;;
    description: "Product Customer Interview Project: URL 2 -
    label: URL 2 -
    Source: JIRA  -customfield_14421 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_url1 {
    type: string
    label: "URL 1"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_url1 ;;
    description: "Product Customer Interview Project: URL 1 -
    label: URL 1 -
    Source: JIRA  -customfield_14422 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_incentive_source {
    type: string
    label: "Incentive Source"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_incentive_source ;;
    description: "Product Customer Incentive Source -
    label: Incentive Source -
    Source: JIRA  -customfield_14639 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_product_client_is_using {
    type: string
    label: "Product client is using"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_product_client_is_using ;;
    description: "Product Customer Interview Project: Product client is using -
    label: PCI - Product client is using -
    Source: JIRA  -customfield_14665 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_marketing_question_1 {
    type: string
    label: "Marketing question 1"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_marketing_question_1 ;;
    description: "Product Customer Interview Project: PCI - Marketing question 1 -
    label: PCI - Marketing question 1 -
    Source: JIRA  -customfield_14669 -
    Business Owner: ivan.ivanko@deel.com."
    }

  dimension: pci_marketing_question_2 {
    type: string
    label: "Marketing question 2"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_marketing_question_2 ;;
    description: "Product Customer Interview Project: PCI - Marketing question 2 -
    label: PCI - Marketing question 2 -
    Source: JIRA  -customfield_14670 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: pci_marketing_question_3 {
    type: string
    label: "Marketing question 3"
    group_label: "Product Customer Interview"
    sql: ${TABLE}.pci_marketing_question_3 ;;
    description: "Product Customer Interview Project: PCI - Marketing question 3 -
    label: PCI - Marketing question 3 -
    Source: JIRA  -customfield_14671 -
    Business Owner: ivan.ivanko@deel.com."
  }

  dimension: customfield_11252_domain {
    type: string
    label: "Domain"
    sql: ${TABLE}.customfield_11252_domain ;;
    description: "Service Desk:  Domain  -
    Source: JIRA  - customfield_11252 -
    Business Owner: sebastian.johnson@deel.com."
  }

    dimension: customfield_10018_parent_link {
    type: string
    label: "Parent Link"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_10018_parent_link ;;
    link: {
      label: "Parent Link"
      url: "{{ value }}"
    }
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_10018
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_15161_request_from_which_team {
    type: string
    label: "Request From Which Team"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_15161_request_from_which_team ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_15161
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_15162_complexity {
    type: string
    label: "Complexity"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_15162_complexity ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_15162
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18105_slack_message_url {
    type: string
    label: "Slack Message URL"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18105_slack_message_url ;;
    html: <a href="{{ value }}" target="_blank"><img src="https://avatars.githubusercontent.com/u/6911160?s=280&v=4" height=16 width=16> {{ value }}</a> ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18105
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18108_process_type {
    type: string
    label: "Process Type"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18108_process_type ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18108
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18137_automation_explanation {
    type: string
    label: "Automation Explanation"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18137_automation_explanation ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18137
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18139_zapier_flow_url {
    type: string
    label: "Zapier Flow URL"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18139_zapier_flow_url ;;
    html: <a href="{{ value }}" target="_blank"><img src="https://www.svgrepo.com/show/354596/zapier-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18139
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18140_google_sheet_url {
    type: string
    label: "Google Sheet URL"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18140_google_sheet_url ;;
    html: <a href="{{ value }}" target="_blank"><img src="https://cdn-icons-png.flaticon.com/512/5968/5968557.png" height=16 width=16> {{ value }}</a> ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18140
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18141_looker_url {
    type: string
    label: "Looker URL"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18141_looker_url ;;
    html: <a href="{{ value }}" target="_blank"><img src="https://www.svgrepo.com/show/354012/looker-icon.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18141
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18142_other_url {
    type: string
    label: "Other URL"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18142_other_url ;;
    link: {
      label: "Other URL"
      url: "{{ value }}"
    }
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18142
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18152_time_required_before_automation {
    type: number
    label: "Time Required Before Automation"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18152_time_required_before_automation ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18152
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_18153_time_required_after_automation {
    type: number
    label: "Time Required After Automation"
    group_label: "Automations Project"
    sql: ${TABLE}.customfield_18153_time_required_after_automation ;;
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18153
    Business Owner: hussein.mrad@deel.com."
  }

  dimension_group: customfield_18104_expected_completion_date {
    type: time
    sql: ${TABLE}.customfield_18104_expected_completion_date ;;
    timeframes: [
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    label: "Expected Completion Date"
    group_label: "Automations Project"
    description: "Service Desk: Domain - Automations Project
    Source: JIRA - customfield_18104
    Business Owner: hussein.mrad@deel.com."
  }

  dimension: customfield_20277_product_line {
    type: string
    label: "Product Line"
    group_label: "Payroll Success"
    sql: ${TABLE}.customfield_20277_product_line ;;
    description: "Payroll Success: Product Line
    Source: JIRA - customfield_20277_product_line
    Business Owner: nadia.serhrouchni@deel.com."
  }

  dimension: customfield_20279_responsible_team {
    type: string
    label: "Responsible Team"
    group_label: "Payroll Success"
    sql: ${TABLE}.customfield_20279_responsible_team ;;
    description: "Payroll Success: Responsible Team
    Source: JIRA - customfield_20279_responsible_team
    Business Owner: nadia.serhrouchni@deel.com."
  }

  dimension: customfield_20280_hours_saved {
    type: number
    label: "Hours Saved"
    group_label: "Payroll Success"
    sql: ${TABLE}.customfield_20280_hours_saved ;;
    description: "Payroll Success: Hours Saved
    Source: JIRA - customfield_20280_hours_saved
    Business Owner: nadia.serhrouchni@deel.com."
  }

  dimension: customfield_20281_gap {
    type: string
    label: "GAP"
    group_label: "Payroll Success"
    sql: ${TABLE}.customfield_20281_gap ;;
    description: "Payroll Success: GAP
    Source: JIRA - customfield_20281_gap
    Business Owner: nadia.serhrouchni@deel.com."
  }


  ###--PEOPLE fields - IPO/HCP

  dimension: customfield_13386_reason_for_role {
    label: "Reason For Role"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_13386_reason_for_role ;;
    description: "People - Reason For Role | Source: JIRA - customfield_13386 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18037_org_department_peop {
    label: "Org Department (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18037_org_department_peop ;;
    description: "People - Org Department (PEOP) | Source: JIRA - customfield_18037 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18040_country_peop {
    label: "Country (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18040_country_peop ;;
    description: "People - Country (PEOP) | Source: JIRA - customfield_18040 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18042_department_head_peop {
    label: "Department Head (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18042_department_head_peop ;;
    description: "People - Department Head (PEOP) | Source: JIRA - customfield_18042 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18064_region_peop {
    label: "Region (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18064_region_peop ;;
    description: "People - Region (PEOP) | Source: JIRA - customfield_18064 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18072_hrbp_job_title_peop {
    label: "HRBP Job Title (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18072_hrbp_job_title_peop ;;
    description: "People - HRBP Job Title (PEOP) | Source: JIRA - customfield_18072 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18171_payroll_country_peop {
    label: "Payroll Country (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18171_payroll_country_peop ;;
    description: "People - Payroll Country (PEOP) | Source: JIRA - customfield_18171 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18172_payroll_region_peop {
    label: "Payroll Region (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18172_payroll_region_peop ;;
    description: "People - Payroll Region (PEOP) | Source: JIRA - customfield_18172 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18173_payroll_subregion_peop {
    label: "Payroll Subregion (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18173_payroll_subregion_peop ;;
    description: "People - Payroll Subregion (PEOP) | Source: JIRA - customfield_18173 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18174_payroll_entity_peop {
    label: "Payroll Entity (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18174_payroll_entity_peop ;;
    description: "People - Payroll Entity (PEOP) | Source: JIRA - customfield_18174 | Business Owner: miguel.manzano@deel.com."
  }

  dimension: customfield_18062_hrbp_org_department_peop {
    label: "HRBP Org Department (PEOP)"
    group_label: "People"
    type: string
    sql: ${TABLE}.customfield_18062_hrbp_org_department_peop ;;
    description: "People - HRBP Org Department (PEOP) | Source: JIRA - customfield_18062 | Business Owner: miguel.manzano@deel.com."
  }


#}

}
