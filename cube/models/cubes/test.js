cube(`testCube`, {
  sql: `
    SELECT 
      1 as id,
      'Product A' as product_name,
      'Electronics' as category,
      'Active' as status,
      100 as revenue
    UNION ALL
    SELECT 
      2 as id,
      'Product B' as product_name,
      'Clothing' as category,
      'Inactive' as status,
      250 as revenue
    UNION ALL
    SELECT 
      3 as id,
      'Product C' as product_name,
      'Electronics' as category,
      'Active' as status,
      75 as revenue
  `,

  dimensions: {
    id: {
      sql: `id`,
      type: `number`,
      primaryKey: true
    },

    productName: {
      sql: `product_name`,
      type: `string`,
      title: `Product Name`
    },

    category: {
      sql: `category`,
      type: `string`,
      title: `Category`
    },

    status: {
      sql: `status`,
      type: `string`,
      title: `Status`
    }
  },

  measures: {
    totalRevenue: {
      sql: `revenue`,
      type: `sum`,
      title: `Total Revenue`
    }
  }
});