import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.ActivityMonitor;
using Toybox.Weather;
using Toybox.SensorHistory;


class jwblockView extends WatchUi.WatchFace {

    var screenWidth;
    var screenHeight;
    var scaleFactor;
    var centerX;
    var centerY;

    var backgroundImage; // BitmapResource for Background
    var backgroundTop;

    var hrIcon;
    var calsIcon;
    var stepsIcon;

    var digitImages; // Array to hold bitmaps for time digits
    var backgroundImages; // Array to hold day dependent background
    
    var yellowTwo;

    var smallFont; 
    var smallFont40;
    var smallBoldFont;

    var currentInfo;
    var actInfo;
    var weatherInfo;
    var systemInfo;

    var currentHR;
    var currentCals;
    var currentSteps;
    var currentTemp;
    var currentBatt;
    var lastBodyBattStr as String = "--";

    var temp_posX;
    var temp_posY;
    var date_posX;
    var date_posY;
    var bb_posX;
    var bb_posY;

    var hr_posX;
    var hr_posY;
    var cals_posX;
    var cals_posY;
    var steps_posX;
    var steps_posY;

    var pow_posX;
    var pow_posY;


function initialize() {
    WatchUi.WatchFace.initialize();

    backgroundTop = Application.loadResource(Rez.Drawables.GreenTop) as BitmapResource;

    hrIcon = Application.loadResource(Rez.Drawables.HeartRateIcon);
    calsIcon = Application.loadResource(Rez.Drawables.CalsBurnedIcon);
    stepsIcon = Application.loadResource(Rez.Drawables.StepsIcon);

    smallFont = WatchUi.loadResource(Rez.Fonts.ArvoSmall) as Graphics.FontType;
    smallFont40 = WatchUi.loadResource(Rez.Fonts.Noodle42) as Graphics.FontType;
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

    // Create an array with 7 slots (One for each day of the week)
    backgroundImages = new[7];

    backgroundImages[0] = Application.loadResource(Rez.Drawables.background_Sunday) as BitmapResource;
    backgroundImages[1] = Application.loadResource(Rez.Drawables.background_Monday) as BitmapResource;
    backgroundImages[2] = Application.loadResource(Rez.Drawables.background_Tuesday) as BitmapResource;
    backgroundImages[3] = Application.loadResource(Rez.Drawables.background_Wednesday) as BitmapResource;
    backgroundImages[4] = Application.loadResource(Rez.Drawables.background_Thursday) as BitmapResource;
    backgroundImages[5] = Application.loadResource(Rez.Drawables.background_Friday) as BitmapResource;
    backgroundImages[6] = Application.loadResource(Rez.Drawables.background_Saturday) as BitmapResource;


    temp_posX = 210.0;
    temp_posY = 17.0;
    date_posX = 210.0;
    date_posY = 62.0;
    bb_posX = 290.0;
    bb_posY = 46.0;

    cals_posX = 122.0;
    cals_posY = 330.0;
    hr_posX = 228.0;
    hr_posY = 330.0;
    steps_posX = 335.0;
    steps_posY = 330.0;

    pow_posX = 227.0;
    pow_posY = 400.0;


}
 
    // Load your resources here
    function onLayout(dc as Dc) as Void {

    screenWidth = dc.getWidth();
    screenHeight = dc.getHeight();

    scaleFactor = (screenWidth/454.0);
    centerX = (screenWidth/2);
    centerY = (screenHeight/2);

    }

    function scaleX(x as Float) { return x * scaleFactor;}
    function scaleY(y as Float) { return y * scaleFactor;}

    // Called when this View is brought to the foreground. Restore
    // the state of this View and prepare it to be shown. This includes
    // loading resources into memory.
    function onShow() as Void {
    }

    // Update the view
function onUpdate(dc as Dc) as Void {

    


    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    // dc.drawBitmap(0,0, backgroundImage); 
    drawBackground(dc);


    drawTime(dc, "12:34"); // Test

    // dc.drawBitmap(105, 290, calsIcon);
    // dc.drawBitmap(205, 290, hrIcon);
    // dc.drawBitmap(310, 290, stepsIcon);

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    currentInfo = Toybox.Activity.getActivityInfo();
    actInfo = ActivityMonitor.getInfo();
    weatherInfo = Toybox.Weather.getCurrentConditions();
    systemInfo = Toybox.System.getSystemStats();

    dc.drawText(scaleX(date_posX), scaleY(date_posY), smallFont40, getShortDate(), Graphics.TEXT_JUSTIFY_RIGHT);

    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);

    if (systemInfo != null) {
        var battString = systemInfo.battery.toNumber().toString() + "%";
        dc.drawText(scaleX(pow_posX), scaleY(pow_posY), smallFont40, battString, Graphics.TEXT_JUSTIFY_LEFT);
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    if (weatherInfo != null) {
        currentTemp = weatherInfo.temperature;
        var tempString = formatTempF(currentTemp);
        dc.drawText(scaleX(temp_posX), scaleY(temp_posY), smallFont40, tempString, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    if (actInfo.calories != null) {
        currentCals = actInfo.calories;
        var calsString = formatNumberK(currentCals);
        dc.drawText(scaleX(cals_posX), scaleY(cals_posY), smallFont40, calsString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Cals is Null!");
    }

        if (currentInfo.currentHeartRate != null) {
        currentHR = currentInfo.currentHeartRate;
        var hrString = currentHR.toString(); // Convert Number to String
        dc.drawText(scaleX(hr_posX), scaleY(hr_posY), smallFont40, hrString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Heart rate is Null!");
    }

    if (actInfo.steps != null) {
        currentSteps = actInfo.steps;
        var stepsString = formatNumberK(currentSteps);
        dc.drawText(scaleX(steps_posX), scaleY(steps_posY), smallFont40, stepsString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Steps is Null!");
    }

        // ==== BODY BATTERY (new) ====
    try {
        var bb = getLatestBodyBattery(); // may be null
        if (bb != null) {
            lastBodyBattStr = bb.toString(); // cache latest good value
        }
    } catch (ex) {
        System.println("BodyBattery err: " + ex);
        // keep lastBodyBattStr
    }

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.drawText(scaleX(bb_posX), scaleY(bb_posY), smallFont40, lastBodyBattStr, Graphics.TEXT_JUSTIFY_LEFT);

}


function drawBackground(dc as Dc) as Void {

    var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);

    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    dc.drawBitmap(0,0, backgroundImages[today.day_of_week - 1]); 

}


function drawTime(dc as Dc, timeString as String) as Void {
    var spacing = 2;
    var totalWidth = 0;

    var nowInfo = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
    var hour = nowInfo.hour;
    var minute = nowInfo.min;
    // var hour = 56;
    // var minute = 99;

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

    // Centering
    var x = centerX - (digitImages[0].getWidth() * 2.5);
    var y = scaleY(163.0);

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

    var monthName = today.month;    // still already "Aug"

    return monthName + " " + today.day.toString();
}

function getLatestBodyBattery() as Lang.String or Null {
    // Guard for devices/SDKs that don’t support Body Battery
    if (! (Toybox has :SensorHistory) || !(Toybox.SensorHistory has :getBodyBatteryHistory)) {
        return null;
    }

    // Ask for just ONE entry, newest first (efficient)
    var it = SensorHistory.getBodyBatteryHistory({
        :period => 1,
        :order  => SensorHistory.ORDER_NEWEST_FIRST
    });

    if (it == null) { return null; }
    var sample = it.next();
    if (sample == null) { return null; }

    // sample.data is an integer 0..100
    return sample.data.toNumber().toString() + "%";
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
