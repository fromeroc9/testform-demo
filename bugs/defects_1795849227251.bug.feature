@bug @medium
Feature: Nuevo Defecto

  Background:
    * set run = testruns/SauceDemo-20260612_120001_ah4sw0.run.feature
    * field project = Magento
    * field Status = Done
    * field assignees = fromeroc9

  @bg-1 @adhoc
  Scenario: Sana Sana colita de rana
    Given El sana sana
    When tiene colita derna
    Then no sano hoy ni mañana
    * set status = in_progress
    * set trace = Que pasa si no sana ni hoy ni mañana ?
