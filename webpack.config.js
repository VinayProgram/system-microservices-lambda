module.exports = (options, webpack) => {
  return {
    ...options,
    output: {
      ...options.output,
      library: {
        type: 'commonjs2',
      },
    },
  };
};