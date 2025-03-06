set current_name = 'thomas_test';
set new_name = 'thomas_test_renamed';
update raw.data_team.manual_product_feature_ssot
set product_item_name = $new_name
where product_item_name = $current_name;
