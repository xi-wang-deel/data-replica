view(`ProductRevenueView`, {
  description: `A test view that aggregates product revenue by category and status`,

  cubes: [
    {
      joinPath: testCube,
      includes: '*'
    }
  ],

  dimensions: {
    categoryStatus: {
      sql: `CONCAT(${testCube.category}, ' - ', ${testCube.status})`,
      type: `string`,
      title: `Category & Status`,
      description: `Combined category and status dimension`
    },

    productCount: {
      sql: `${testCube.id}`,
      type: `number`,
      title: `Product ID`,
      description: `Individual product identifier`
    }
  },

  measures: {
    averageRevenue: {
      sql: `${testCube.totalRevenue}`,
      type: `avg`,
      title: `Average Revenue`,
      description: `Average revenue per product`
    },

    productCount: {
      sql: `${testCube.id}`,
      type: `count`,
      title: `Product Count`,
      description: `Total number of products`
    }
  }
});