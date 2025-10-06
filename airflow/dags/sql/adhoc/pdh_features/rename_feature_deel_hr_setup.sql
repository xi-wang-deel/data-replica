set current_name = 'deel_hr_setup';
set new_name = 'deel_hr';
update raw.data_team.manual_product_feature_ssot
set product_item_name = $new_name
where product_item_name = $current_name
;