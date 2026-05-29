object dmVeiculo: TdmVeiculo
  OldCreateOrder = False
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 220
  Width = 300
  object FDConnection: TFDConnection
    Params.Strings = (
      'DriverID=MSSQL')
    LoginPrompt = False
    Left = 48
    Top = 24
  end
  object FDPhysMSSQLDriverLink: TFDPhysMSSQLDriverLink
    Left = 48
    Top = 96
  end
  object FDGUIxWaitCursor: TFDGUIxWaitCursor
    Provider = 'Forms'
    Left = 168
    Top = 24
  end
end
