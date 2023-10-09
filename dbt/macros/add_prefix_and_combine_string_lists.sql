
/*
    Macro: add_prefix_and_combine_string_lists

    Description:
    This macro takes two lists of strings, list1 and list2, along with two prefixes, prefix1 and prefix2.
    It adds the respective prefixes to each string in the input lists and combines the modified lists into a single list.
    Optionally, you can provide rename_suffix1 and rename_suffix2 to rename columns in list1 and list2.

    Parameters:
    - list1: List of strings (column names) to be prefixed with prefix1.
    - list2: List of strings (column names) to be prefixed with prefix2.
    - prefix1: Prefix to be added to each string in list1.
    - prefix2: Prefix to be added to each string in list2.
    - rename_suffix1 (optional): Suffix to rename columns in list1.
    - rename_suffix2 (optional): Suffix to rename columns in list2.

    Example Usage:
    {% set list1 = ['item1', 'item2', 'item3'] %}
    {% set list2 = ['item4', 'item5', 'item6'] %}
    {% set prefix1 = 'prefix1.' %}
    {% set prefix2 = 'prefix2.' %}
    {% set rename_suffix1 = '_new1' %}  -- Optional renaming suffix for list1
    {% set rename_suffix2 = '_new2' %}  -- Optional renaming suffix for list2

    {% set combined_lists = add_prefix_and_combine_string_lists(list1, list2, prefix1, prefix2, rename_suffix1, rename_suffix2) %}

    -- Now you can use the combined_lists variable in your SQL queries or models.
*/

{% macro add_prefix_and_combine_string_lists(list1, list2, prefix1, prefix2, rename_suffix1='', rename_suffix2='') %}
    {% set modified_list1 = [] %}
    {% set modified_list2 = [] %}

    {% for item in list1 %}
        {% if rename_suffix1 %}
            {% set modified_item = prefix1 ~ item ~ ' as ' ~ item ~ rename_suffix1 %}
        {% else %}
            {% set modified_item = prefix1 ~ item %}
        {% endif %}
        {% set modified_list1 = modified_list1.append(modified_item) %}
    {% endfor %}

    {% for item in list2 %}
        {% if rename_suffix2 %}
            {% set modified_item = prefix2 ~ item ~ ' as ' ~ item ~ rename_suffix2 %}
        {% else %}
            {% set modified_item = prefix2 ~ item %}
        {% endif %}
        {% set modified_list2 = modified_list2.append(modified_item) %}
    {% endfor %}

    {% set combined_list = modified_list1 + modified_list2 %}

    {{ return(combined_list) }}
{% endmacro %}
