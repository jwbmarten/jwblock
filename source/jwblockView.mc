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

    var tempAndDateFont;
    var TimeFont;
    var AMPMFont;
    var StatsFont;
    var BatteryFont;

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

    tempAndDateFont = WatchUi.loadResource(Rez.Fonts.tempAndDateFont) as Graphics.FontType;
    TimeFont = WatchUi.loadResource(Rez.Fonts.Time) as Graphics.FontType;
    AMPMFont = WatchUi.loadResource(Rez.Fonts.AMPM) as Graphics.FontType;
    StatsFont = WatchUi.loadResource(Rez.Fonts.Stats) as Graphics.FontType;
    BatteryFont = WatchUi.loadResource(Rez.Fonts.BatteryFont) as Graphics.FontType;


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
    bb_posX = 288.0;
    bb_posY = 48.0;

    cals_posX = 122.0;
    cals_posY = 330.0;
    hr_posX = 228.0;
    hr_posY = 330.0;
    steps_posX = 335.0;
    steps_posY = 330.0;

    pow_posX = 222.0;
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


    drawTime(dc); // Test


    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    currentInfo = Toybox.Activity.getActivityInfo();
    actInfo = ActivityMonitor.getInfo();
    weatherInfo = Toybox.Weather.getCurrentConditions();
    systemInfo = Toybox.System.getSystemStats();

    //////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////// TOP BANNER ////////////////////

    ////////// Draw DATE
    dc.drawText(scaleX(date_posX), scaleY(date_posY), tempAndDateFont, getShortDate(), Graphics.TEXT_JUSTIFY_RIGHT);


    ////////// Draw TEMPERATURE
    if (weatherInfo != null) {
        currentTemp = weatherInfo.temperature;
        var tempString = formatTempF(currentTemp);
        dc.drawText(scaleX(temp_posX), scaleY(temp_posY), tempAndDateFont, tempString, Graphics.TEXT_JUSTIFY_RIGHT);
    }

    ////////// Draw BODY BATTERY
    try {
        var bb = getLatestBodyBattery(); // may be null
        if (bb != null) {
            lastBodyBattStr = bb.toString(); // cache latest good value
        }
    } catch (ex) {
        System.println("BodyBattery err: " + ex);
        // keep lastBodyBattStr
    }
    dc.drawText(scaleX(bb_posX), scaleY(bb_posY), tempAndDateFont, lastBodyBattStr, Graphics.TEXT_JUSTIFY_LEFT);

    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

    //////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////// MIDDLE BANNER ////////////////////

    ////////// Draw #CALS BURNED
    if (actInfo.calories != null) {
        currentCals = actInfo.calories;
        var calsString = formatNumberK(currentCals);
        dc.drawText(scaleX(cals_posX), scaleY(cals_posY), StatsFont, calsString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Cals is Null!");
    }

    ////////// Draw #HEART RATE
    if (currentInfo.currentHeartRate != null) {
        currentHR = currentInfo.currentHeartRate;
        var hrString = currentHR.toString(); // Convert Number to String
        dc.drawText(scaleX(hr_posX), scaleY(hr_posY), StatsFont, hrString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Heart rate is Null!");
    }

    ////////// Draw #STEPS
    if (actInfo.steps != null) {
        currentSteps = actInfo.steps;
        var stepsString = formatNumberK(currentSteps);
        dc.drawText(scaleX(steps_posX), scaleY(steps_posY), StatsFont, stepsString, Graphics.TEXT_JUSTIFY_CENTER);
    } else {
        System.println("Steps is Null!");
    }

    //////////////////////////////////////////////////////////////////////////////////////////////////////////////
    /////////////////////////////// BOTTOM BANNER ////////////////////

    // Set font to black to draw battery level
    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);

    ////////// Draw BATTERY
    if (systemInfo != null) {
        var battString = systemInfo.battery.toNumber().toString() + "%";
        dc.drawText(scaleX(pow_posX), scaleY(pow_posY), BatteryFont, battString, Graphics.TEXT_JUSTIFY_LEFT);
    }

}


function drawBackground(dc as Dc) as Void {

    var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);

    dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
    dc.clear();

    dc.drawBitmap(0,0, backgroundImages[today.day_of_week - 1]); 

}

function drawTime(dc as Dc) as Void {
    var yellow = 0xFFEABD42;
    dc.setColor(yellow, Graphics.COLOR_TRANSPARENT);

    // Build the time string you’ll actually draw
    var now  = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
    var hour = now.hour;
    var minute = now.min;

    var is24 = false; // or your is24hPref()
    var ampm = "";
    if (!is24) {
        ampm = (hour < 12) ? "AM" : "PM";
        var h12 = hour % 12;
        hour = (h12 == 0) ? 12 : h12;
    }
    var timeText = hour.toString() + ":" + (minute < 10 ? "0" : "") + minute.toString();

    // Vertically center using text height (y is the baseline)
    var x = scaleX(200.0);
    var y = scaleY(138.0);

    // Draw the main time centered
    dc.drawText(x, y, TimeFont, timeText, Graphics.TEXT_JUSTIFY_CENTER);

    // ---- AM/PM to the right of the time ----
    if (!is24) {
        // Measure how wide the time text is
        var timeW = dc.getTextWidthInPixels(timeText, TimeFont);

        // Padding between time and AM/PM
        var pad = scaleX(8.0); // tweak as you like

        // X position: right edge of centered time = centerX + timeW/2
        var ampmX = (x + (timeW / 2) + pad).toNumber();

        // Align vertically with the time baseline, or nudge up a bit:
        var ampmH = dc.getTextWidthInPixels("AM", AMPMFont); // smaller font
        var ampmY = (y + dc.getFontHeight(TimeFont)/2); 
        // 0.5 centers by bbox; 0.55 often looks nicer visually

        dc.setColor(yellow, Graphics.COLOR_TRANSPARENT);
        dc.drawText(ampmX, ampmY, AMPMFont, ampm, Graphics.TEXT_JUSTIFY_LEFT);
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
