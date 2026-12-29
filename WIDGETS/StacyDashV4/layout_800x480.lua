-- TX16S MK3 (800x480). Positions and fonts only: no telemetry, no alerts.
-- tests/layout_test.lua locks the resulting drawing object by object.
return function(font)
  return {
    w=800, h=480, minZoneW=760, minZoneH=420,
    top = {
      x=10, y=8, h=36, lineY=46,
      nameX=10, nameY=6, nameW=260, nameFont=font.smallBold,
      timerX=300, timerY=-1, timerW=200, timerFont=font.midBold,
      armX=500, armY=5, armW=200, armFont=font.smallBold,
      battW=20, battH=28, terminalW=10, terminalH=3, battGap=14,
      signalW=36, signalStep=10, signalBarW=6, signalHeights={ 6, 10, 14, 18 },
      tapX1=700, tapX2=766, tapY2=52,
    },
    pic = { x=10, y=56, w=280, h=180, r=7, footerH=28, footerTextY=5, emptyUp=8 },
    gov = { x=10, y=246, w=280, h=108, r=7, titleY=14, titleFont=font.smallBold,
            stateY=50, stateFont=font.midBold },
    hero = { x=300, y=56, w=490, h=140, r=7,
             titleX=14, titleY=3, titleW=285, titleFont=font.smallBold,
             rpmX=14, rpmY=42, rpmW=230, rpmFont=font.doubleBold,
             statsPad=14, statsW=170, statsLabelW=70, statsY=25, statsStep=60,
             statsLabelFont=font.smallBold, statsFont=font.smallBold },
    tiles = { x=300, y=206, w=490, h=148, r=7, gap=8, pad=10, dividerPad=8,
              labelY=10, unitW=35, valueY=54, valueFont=font.midBold, footerUp=22 },
    bot = { x=10, y=366, w=780, headerY=2, barY=26, barH=44, footY=4,
            warningX=150, footW=220, percentY=2, percentMinW=40,
            percentFont=font.smallBold },
    elrs = {
      radius=7, titleFont=font.smallBold,
      hero = { x=10, y=56, w=250, h=298, pad=14, titleY=20, valueY=74,
               minY=170, stateY=238, stateFont=font.smallBold },
      tiles = { x=270, gap=8, w=168, rows={ { 56, 91 }, { 155, 91 }, { 256, 98 } },
                pad=10, labelY=8, unitW=44, valueY=36, valueFont=font.smallBold,
                footerUp=24 },
      footer = { x=10, y=366, w=780, h=96, pad=14, titleY=16, summaryY=60 },
    },
  }
end
