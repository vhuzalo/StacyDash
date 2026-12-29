-- TX15 (480x320). Positions and fonts only: no telemetry, no alerts.
-- The same font flags draw smaller glyphs here than on the 800x480 radio.
return function(font)
  return {
    w=480, h=320, minZoneW=460, minZoneH=280,
    top = {
      x=6, y=0, h=32, lineY=33,
      -- EdgeTX draws its menu logo over the top-left corner.
      nameX=50, nameY=7, nameW=134, nameFont=font.bold,
      timerX=186, timerY=-3, timerW=108, timerFont=font.midBold,
      armX=294, armY=7, armW=114, armFont=font.bold,
      -- Several disable flags wrap onto a second line in the small font.
      flagsY=0, flagsFont=font.small,
      battW=15, battH=21, terminalW=7, terminalH=2, battGap=10,
      signalW=27, signalStep=7, signalBarW=5, signalHeights={ 5, 9, 13, 17 },
      tapX1=410, tapX2=462, tapY2=36,
    },
    pic = { x=6, y=39, w=156, h=100, r=5, footerH=20, footerTextY=1, emptyUp=8,
            compactError=true },
    gov = { x=6, y=145, w=156, h=76, r=5, titleY=8, titleFont=font.bold,
            stateY=34, stateFont=font.mid },
    hero = { x=168, y=39, w=306, h=88, r=5,
             titleX=8, titleY=4, titleW=170, titleFont=font.bold,
             rpmX=8, rpmY=21, rpmW=190, rpmFont=font.doubleBold,
             statsPad=8, statsW=106, statsLabelW=34, statsY=11, statsStep=36,
             statsLabelFont=font.bold, statsLabelDrop=6, statsFont=font.mid },
    tiles = { x=168, y=133, w=306, h=88, r=5, gap=6, pad=3, dividerPad=6,
              labelY=5, unitW=27, valueY=24, valueFont=font.midBold, footerUp=20 },
    bot = { x=6, y=225, w=468, headerY=0, barY=20, barH=42, footY=4,
            warningX=80, footW=140, percentY=4, percentMinW=52,
            percentFont=font.smallBold },
    elrs = {
      radius=5, titleFont=font.bold,
      hero = { x=6, y=39, w=158, h=196, pad=0, titleY=10, valueY=40,
               minY=122, stateY=162, stateFont=font.bold },
      tiles = { x=170, gap=6, w=97, rows={ { 39, 61 }, { 106, 61 }, { 173, 62 } },
                pad=4, labelY=3, unitW=36, valueY=17, valueFont=font.smallBold,
                footerUp=18 },
      footer = { x=6, y=241, w=468, h=72, pad=8, titleY=12, summaryY=40 },
    },
  }
end
