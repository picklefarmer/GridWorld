extends Node

signal resetMic()
signal goForward(inch:float,track:int)
signal syncLip
signal beatOff(beatNumber:int,delta:float)
signal floatMic(micAmp:float,delta:float)
signal updateVol(volume:float)
signal updateProgress(micAmp:float,micProg:float)
signal meter_Progress(length:float,trackNumber:int)
signal meterColor(color:int,track: int)
signal changeLevel()
signal endGame()
signal winnerOrder(winners:Array)
signal timerStart
signal timerStop
signal timeDisplay(winnerTimes:Array)
signal bumpTempo
signal updatePreview
signal updateStanding(winnerList:Array)
signal countdown
signal statComplete
signal pauseProcess
signal playProcess
signal showStanding(character:int, color:Color)
signal resetColors
signal revolveCamera
signal startStat
signal previewOff
signal previewOn
signal difficulty(value:int)
signal characterStart
signal characterSelectInput
signal toggleWinLabel
signal previewSpeed(value:float)
signal finishLap(value:int)
signal updateMin(value:float)
signal updateBPM(value:float)
