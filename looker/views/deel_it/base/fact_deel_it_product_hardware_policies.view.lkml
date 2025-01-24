view: fact_deel_it_product_hardware_policies {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.fact_deel_it_product_hardware_policies
   -- if prod -- analytics.deel_it.fact_deel_it_product_hardware_policies
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'PETE_OWLETT' ;;
## Created date:10/23/24;;
## Updated date:10/23/24;;
## Description:'Indicates current customer organization settings for product hardware policies such as default end of contract options. Organizations can specify org wide settings and them specific overrides down to which individual products people in each team can order from the catalogue.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: hardware_policy_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.hardware_policy_id ;;
    description: "Foreign key for the overall hardware policy"
  }

  dimension: id {
    primary_key: yes
    type: string
    label: "Product Hardware Policy (PK)"
    group_label: "IDs"
    sql: ${TABLE}.id ;;
    description: "Primary key for the product hardware policy"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/organizations/{{value}}/details](https://admin.app.hofy.com/organizations/{{value}}/details)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.organization_id ;;
    description: "UUID for the organization for whom this policy applied"
  }

  dimension: product_id {
    type: string
    group_label: "IDs"
    html: <a href="[https://admin.app.hofy.com/products/{{value}}/detail](https://admin.app.hofy.com/products/{{value}}/detail)" target="_blank"><img src="https://www.deel.com/favicon.ico" height=16 width=16> {{ value }}</a> ;;
    sql: ${TABLE}.product_id ;;
    description: "UUID for the products to which this policy applies"
  }

  dimension: hardware_policy_name {
    type: string
    group_label: "Hardware Policy"
    sql: ${TABLE}.hardware_policy_name ;;
    description: "Name of the hardware policy. Typically this is names of teams in the customer org e.g. engineering, marketing."
  }

  dimension: organization_name {
    type: string
    group_label: "Organization"
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization for whom this policy applies"
  }

  dimension: parent_product_category {
    type: string
    group_label: "Product"
    sql: ${TABLE}.parent_product_category ;;
    description: "Parent product category to which this policy applies"
  }

  dimension: product_brand {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_brand ;;
    description: "Brand to which this policy applies"
  }

  dimension: product_category {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_category ;;
    description: "Product category to which this policy applies"
  }

  dimension: product_name {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_name ;;
    description: "Product name to which this policy applies"
  }

  dimension: product_tier {
    type: string
    group_label: "Product"
    sql: ${TABLE}.product_tier ;;
    description: "Product tier to which this policy applies"
  }

  dimension: is_refurbished {
    type: yesno
    group_label: "Product"
    sql: ${TABLE}.is_refurbished ;;
    description: "Whether this policy applies only to refurbished items."
  }

#}

}

