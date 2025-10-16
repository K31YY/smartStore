const Estore = artifacts.require("Estore");

module.exports = function (deployer) {
  deployer.deploy(Estore);
};