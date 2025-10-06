include: "../base/salesforce_users.view.lkml"

view: +salesforce_users {
  parameter: dimension_selection {
    group_label: "Dynamic Dimension"
    group_item_label: "Select Dimension"
    description: "Lets a user pick a segmentation to break down charts/tables by, e.g. Region"
    type: string
    allowed_value: {value: "Region"}
    allowed_value: {value: "Sub-Region"}
    allowed_value: {value: "Segment"}
    allowed_value: {value: "Product"}
    allowed_value: {value: "Role"}
    allowed_value: {value: "Manager"}
    allowed_value: {value: "Name"}
    allowed_value: {value: "All Dimensions"}
  }


  dimension: selected_dimension {
    group_label: "Dynamic Dimension"
    group_item_label: "Dimension Field"
    description: "Dynamic grouping based on the Segmentation value"
    type: string
    sql:
      case
        when {% parameter dimension_selection %} = 'Region' then  ${region}
        when {% parameter dimension_selection %} = 'Sub-Region' then ${sub_region}
        when {% parameter dimension_selection %} = 'Segment' then ${segment}
        when {% parameter dimension_selection %} = 'Product' then ${products}
        when {% parameter dimension_selection %} = 'Role' then ${role}
        when {% parameter dimension_selection %} = 'Manager' then ${manager_name}
        when {% parameter dimension_selection %} = 'Name' then ${name}
        else null
      end ;;
  }
}
