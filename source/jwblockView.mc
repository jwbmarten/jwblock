import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

using Toybox.Time;
using Toybox.Time.Gregorian;

class jwblockView extends WatchUi.WatchFace {

    var backgroundImage; // BitmapResource for Background

    var digitImages; // Array to hold bitmaps
    
    var yellowTwo;
function initialize() {
    WatchUi.WatchFace.initialize();

    backgroundImage = Application.loadResource(Rez.Drawables.GreenSimple) as BitmapResource;

    yellowTwo = Application.loadResource(Rez.Drawables.block_2_yellow) as BitmapResource;

    // Create an array with 11 slots (0-9 + colon)
    digitImages = new [11];

    digitImages[0] = Application.loadResource(Rez.Drawables.block_0) as BitmapResource;
    digitImages[1] = Application.loadResource(Rez.Drawables.block_1) as BitmapResource;
    digitImages[2] = Application.loadResource(Rez.Drawables.block_2) as BitmapResource;
    digitImages[3] = Application.loadResource(Rez.Drawables.block_3) as BitmapResource;
    digitImages[4] = Application.loadResource(Rez.Drawables.block_4) as BitmapResource;
    digitImages[5] = Application.loadResource(Rez.Drawables.block_5) as BitmapResource;
    digitImages[6] = Application.loadResource(Rez.Drawables.block_6) as BitmapResource;
    digitImages[7] = Application.loadResource(Rez.Drawables.block_7) as BitmapResource;
    digitImages[8] = Application.loadResource(Rez.Drawables.block_8) as BitmapResource;
    digitImages[9] = Application.loadResource(Rez.Drawables.block_9) as BitmapResource;
    digitImages[10] = Application.loadResource(Rez.Drawables.block_colon) as BitmapResource;


}

    // Load your resources here
    function onLayout(dc as Dc) as Void {

    }

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
function onUpdate(dc as Dc) as Void {
    dc.drawBitmap(0, 0, backgroundImage);

    var font = WatchUi.loadResource(Rez.Fonts.ArvoTest) as Graphics.FontType;


    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    var nowInfo = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
    var hour = nowInfo.hour;
    var minute = nowInfo.min;
    var clockTime = System.getClockTime();
    var timeString = Lang.format("$1$:$2$", [clockTime.hour, clockTime.min.format("%02d")]);

    System.println("Time string: " + timeString);

    // ✅ Use getTextWidth for bitmap fonts
    var textWidth = 90;
    var x = (454) / 2;
    var y = (454 -162) / 2;

    dc.drawText(x, y, font, timeString, Graphics.TEXT_JUSTIFY_CENTER);
}





function drawTime(dc as Dc, timeString as String) as Void {
    var spacing = 2;
    var totalWidth = 0;

    var nowInfo = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
    var hour = nowInfo.hour;
    var minute = nowInfo.min;

    // Hour digits
    var digitOne = hour / 10;  // tens digit
    var digitTwo = hour % 10;  // ones digit

    // Minute digits
    var digitThree = minute / 10; 
    var digitFour = minute % 10; 


    // Calculate total width
    for (var i = 0; i < timeString.length(); i++) {
        var img;

        img = digitImages[0];

        totalWidth += img.getWidth() + spacing;
    }

    totalWidth -= spacing;

    // Centering for 454x454 screen
    var x = (454 - totalWidth) / 2;
    var y = (454 - 128) / 2;

    // Draw each digit
    for (var i = 0; i < timeString.length(); i++) {

        var img;

        if (i == 0){
            // img = digitImages[digitOne];
            img = yellowTwo;
        } else if (i == 1){
            // img = digitImages[digitTwo];
            img = yellowTwo;
        } else if (i == 2){
            img = digitImages[10];
        } else if (i == 3){
            img = digitImages[digitThree];
        } else {
            img = digitImages[digitFour];
        }
        // var ch = timeString[i];
        

        // if (ch == ":") {
        //     img = digitImages[10];
        // } else {
        //     var digit = ch.toNumber();
        //     if (digit == null) { continue; }
        //     img = digitImages[digit];
        // }

        dc.drawBitmap(x, y, img);
        x += img.getWidth() + spacing;
    }
}




    // Called when this View is removed from the screen. Save the
    // state of this View here. This includes freeing resources from
    // memory.
    function onHide() as Void {
    }

    // The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() as Void {
    }

    // Terminate any active timers and prepare for slow updates.
    function onEnterSleep() as Void {
    }

}
