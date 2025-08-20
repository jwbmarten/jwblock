import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.ActivityMonitor;
using Toybox.Weather;

class jwblockView extends WatchUi.WatchFace {

    var backgroundImage; // BitmapResource for Background
    var backgroundTop;

    var hrIcon;
    var calsIcon;
    var stepsIcon;

    var digitImages; // Array to hold bitmaps
    
    var yellowTwo;

    var smallFont; 
    var smallFont40;
    var smallBoldFont;

    var currentInfo;
    var actInfo;
    var weatherInfo;

    var currentHR;
    var currentCals;
    var currentSteps;
    var currentTemp;

function initialize() {
    WatchUi.WatchFace.initialize();

    backgroundImage = Application.loadResource(Rez.Drawables.BlackTrisection) as BitmapResource;
    backgroundTop = Application.loadResource(Rez.Drawables.GreenTop) as BitmapResource;

    hrIcon = Application.loadResource(Rez.Drawables.HeartRateIcon);
    calsIcon = Application.loadResource(Rez.Drawables.CalsBurnedIcon);
    stepsIcon = Application.loadResource(Rez.Drawables.StepsIcon);

    smallFont = WatchUi.loadResource(Rez.Fonts.ArvoSmall) as Graphics.FontType;
    smallFont40 = WatchUi.loadResource(Rez.Fonts.ArvoSmall40) as Graphics.FontType;
    smallBoldFont = WatchUi.loadResource(Rez.Fonts.ArvoSmallBold) as Graphics.FontType;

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


    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    dc.drawBitmap(0,0, backgroundImage); 


    drawTime(dc, "12:34"); // Test

    dc.drawBitmap(100, 310, calsIcon);
    dc.drawBitmap(200, 310, hrIcon);
    dc.drawBitmap(300, 310, stepsIcon);

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    currentInfo = Toybox.Activity.getActivityInfo();
    actInfo = ActivityMonitor.getInfo();
    weatherInfo = Toybox.Weather.getCurrentConditions();

    dc.drawText(223, 75, smallFont, getShortDate(), Graphics.TEXT_JUSTIFY_CENTER);

    if (weatherInfo != null) {
        currentTemp = weatherInfo.temperature;
        var tempString = formatTempF(currentTemp);
        dc.drawText(223, 20, smallFont, tempString, Graphics.TEXT_JUSTIFY_CENTER);
    }

    if (actInfo.calories != null) {
        currentCals = actInfo.calories;
        var calsString = formatNumberK(currentCals);
        dc.drawText(123, 360, smallFont40, calsString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Steps is Null!");
    }

        if (currentInfo.currentHeartRate != null) {
        currentHR = currentInfo.currentHeartRate;
        var hrString = currentHR.toString(); // Convert Number to String
        dc.drawText(223, 360, smallFont40, hrString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Heart rate is Null!");
    }

    if (actInfo.steps != null) {
        currentSteps = actInfo.steps;
        var stepsString = formatNumberK(currentSteps);
        dc.drawText(323, 360, smallFont40, stepsString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Steps is Null!");
    }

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
    var y = (454 - 118) / 2;

    // Draw each digit
    for (var i = 0; i < timeString.length(); i++) {

        var img;

        if (i == 0){
            img = digitImages[digitOne];
            // img = yellowTwo;
        } else if (i == 1){
            img = digitImages[digitTwo];
            // img = yellowTwo;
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



function formatNumberK(value as Lang.Number) as Lang.String {
    if (value >= 1000) {
        // Convert to integer tenths of a thousand
        var tenths = (value / 100) as Number; // e.g., 1300 -> 13
        var mainPart = tenths / 10;           // e.g., 1
        var decimalPart = tenths % 10;        // e.g., 3

        // If divisible by 10, show without decimal
        if (decimalPart == 0) {
            return mainPart.toString() + "k"; // e.g., 1k
        } else {
            return mainPart.toString() + "." + decimalPart.toString() + "k"; // e.g., 1.3k
        }
    } else {
        return value.toString();
    }
}


function formatTempF(celsius as Lang.Numeric) as Lang.String {
    if (celsius == null) {
        return "--F";
    }

    // Convert and round
    var fahrenheit = (celsius * 9) / 5 + 32;
    var rounded = (fahrenheit + 0.5).toNumber(); // round to int

    // Return as string with F
    return rounded.toString() + "°F";
}

function getShortDate() as Lang.String {
    var today = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);


    var dayName = today.day_of_week;            // already "Wed"
    var monthName = today.month;    // still already "Aug"

    return dayName + ", " + monthName + " " + today.day.toString();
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
