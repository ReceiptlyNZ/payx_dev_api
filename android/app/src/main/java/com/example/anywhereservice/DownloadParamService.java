// package com.lilno.heartbeat;

// import android.app.IntentService;
// import android.content.Intent;
// import android.os.Handler;
// import android.os.Looper;
// import android.os.IBinder;
// import android.util.Log;

// import androidx.annotation.Nullable;
// import com.google.gson.Gson;
// import com.google.gson.JsonElement;
// import com.google.gson.JsonParseException;
// import com.google.gson.JsonParser;
// import com.google.gson.JsonSyntaxException;
// import com.pax.market.android.app.sdk.StoreSdk;
// import com.pax.market.api.sdk.java.base.constant.ResultCode;
// import com.pax.market.api.sdk.java.base.dto.DownloadResultObject;
// import com.pax.market.api.sdk.java.base.exception.NotInitException;
// import com.pax.market.api.sdk.java.base.exception.ParseXMLException;

// import org.apache.commons.io.FileUtils;

// import java.io.File;
// import java.io.FileWriter;
// import java.io.IOException;
// import java.nio.charset.StandardCharsets;
// import java.text.SimpleDateFormat;
// import java.util.ArrayList;
// import java.util.HashMap;
// import java.util.LinkedHashMap;
// import java.util.List;
// import java.util.Map;

// import io.flutter.plugin.common.MethodChannel;
// import io.flutter.embedding.engine.FlutterEngine;
// import io.flutter.embedding.engine.FlutterEngineCache;
// import io.flutter.embedding.engine.dart.DartExecutor;

// public class DownloadParamService extends IntentService {

//     private static final String TAG = DownloadParamService.class.getSimpleName();
//     public static String saveFilePath;
//     private static SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
//     private static final String CHANNEL = "com.lilno.heartbeat/params";

//     public DownloadParamService() {
//         super("DownloadParamService");
//     }

//     @Nullable
//     @Override
//     public IBinder onBind(Intent intent) {
//         return null;
//     }

//     @Override
//     public void onCreate() {
//         super.onCreate();

//         // Start foreground service to prevent the service from being killed by the system
//         NotificationUtils.startForeground(this, "Downloading parameters", "Please wait...");

//         // Instantiate a FlutterEngine.
//         FlutterEngine flutterEngine = new FlutterEngine(this);
//         // Start executing Dart code in the FlutterEngine.
//         flutterEngine.getDartExecutor().executeDartEntrypoint(
//             DartExecutor.DartEntrypoint.createDefault()
//         );
//         // Cache the FlutterEngine to be used by FlutterActivity or other components.
//         FlutterEngineCache
//             .getInstance()
//             .put("my_engine_id", flutterEngine);



//   // Call SDK API to download parameter files into your specific directory
//         DownloadResultObject downloadResult = null;
//         try {
//             Log.i(TAG, "call sdk API to download parameter");
//             downloadResult = StoreSdk.getInstance().paramApi().downloadParamToPath(getApplication().getPackageName(), BuildConfig.VERSION_CODE, saveFilePath);
//         } catch (NotInitException e) {
//             Log.e(TAG, "e:" + e);
//         }

//         // businesscode==0, means download successful, if not equal to 0, please check the return message when need.
//         if (downloadResult != null) {
//             if (downloadResult.getBusinessCode() == ResultCode.SUCCESS.getCode()) {
//                 Log.i(TAG, "download successful.");
//                 // Start to add your own logic.
//                 // Send the parameters back to the Flutter app
//                 sendParamsToFlutterApp();
//             } else {
//                 // Check the Error Code and Error Message for fail reason
//                 Log.e(TAG, "ErrorCode: " + downloadResult.getBusinessCode() + " ErrorMessage: " + downloadResult.getMessage());
//                 // Notify Flutter app about the failure
//                 sendFailureToFlutterApp(downloadResult.getMessage());
//             }
//         }






//     }

//     @Override
//     protected void onHandleIntent(@Nullable Intent intent) {
//         // Perform your background operations here
//         saveFilePath = getFilesDir() + "/YourPath/";

//         // Call SDK API to download parameter files into your specific directory
//         DownloadResultObject downloadResult = null;
//         try {
//             Log.i(TAG, "call sdk API to download parameter");
//             downloadResult = StoreSdk.getInstance().paramApi().downloadParamToPath(getApplication().getPackageName(), BuildConfig.VERSION_CODE, saveFilePath);
//         } catch (NotInitException e) {
//             Log.e(TAG, "e:" + e);
//         }

//         // businesscode==0, means download successful, if not equal to 0, please check the return message when need.
//         if (downloadResult != null) {
//             if (downloadResult.getBusinessCode() == ResultCode.SUCCESS.getCode()) {
//                 Log.i(TAG, "download successful.");
//                 // Start to add your own logic.
//                 // Send the parameters back to the Flutter app
//                 sendParamsToFlutterApp();
//             } else {
//                 // Check the Error Code and Error Message for fail reason
//                 Log.e(TAG, "ErrorCode: " + downloadResult.getBusinessCode() + " ErrorMessage: " + downloadResult.getMessage());
//                 // Notify Flutter app about the failure
//                 sendFailureToFlutterApp(downloadResult.getMessage());
//             }
//         }
//     }

//     private void sendParamsToFlutterApp() {
//         // Get specific display data resource <File>sys_cap.p</File>
//         File parameterFile = getDisplayFile();

//         if (parameterFile != null) {
//             List<Map<String, Object>> datalist = getParameters(parameterFile);

//             // Log all the parameters
//             for (Map<String, Object> param : datalist) {
//                 Log.i(TAG, "Parameter: " + param.get("label") + " = " + param.get("value"));
//             }

//            // Send the data back to the Flutter app
//             FlutterEngine flutterEngine = FlutterEngineCache.getInstance().get("my_engine_id");
//             if (flutterEngine != null) {
//                 Handler mainHandler = new Handler(Looper.getMainLooper());
//                 mainHandler.post(() -> {
//                     new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
//                         .invokeMethod("sendData", datalist);
//                 });
//             } else {
//                 Log.e(TAG, "FlutterEngine not found in cache");
//             }

//             // Optionally, send a broadcast to notify that the parameters are available
//             Intent intent = new Intent("com.lilno.heartbeat.PARAMS_DOWNLOADED");
//             sendBroadcast(intent);
//         } else {
//             Log.i(TAG, "parameterFile is null ");
//             sendFailureToFlutterApp("Download file not found. This demo only accepts parameter file with name 'sys_cap.p'");
//         }
//     }

//     private void saveParamsToFile(List<Map<String, Object>> datalist) {
//         File file = new File(getFilesDir(), "params.json");
//         try (FileWriter writer = new FileWriter(file)) {
//             writer.write(new Gson().toJson(datalist));
//             Log.i(TAG, "Parameters saved to file: " + file.getAbsolutePath());
//         } catch (IOException e) {
//             Log.e(TAG, "Failed to save parameters to file", e);
//         }
//     }

//     private void sendFailureToFlutterApp(String errorMessage) {
//         FlutterEngine flutterEngine = FlutterEngineCache.getInstance().get("my_engine_id");
//         if (flutterEngine != null) {
//             Handler mainHandler = new Handler(Looper.getMainLooper());
//             mainHandler.post(() -> {
//                 new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
//                     .invokeMethod("sendFailure", errorMessage);
//             });
//         } else {
//             Log.e(TAG, "FlutterEngine not found in cache");
//         }
//     }

//     @Nullable
//     private File getDisplayFile() {
//         File parameterFile = null;
//         File[] filelist = new File(saveFilePath).listFiles();
//         if (filelist != null && filelist.length > 0) {
//             for (File f : filelist) {
//                 // Noted. this is for demo only, here hard code the xml name to "sys_cap.p". this demo will only parse with the specified file name
//                 if ("access_param.p".equals(f.getName())) {
//                     parameterFile = f;
//                 }
//             }
//         }
//         return parameterFile;
//     }

//     @Nullable
//     private List<Map<String, Object>> getParameters(File parameterFile) {
//         try {
//             // Parse the download parameter xml file for display.
//             List<Map<String, Object>> datalist = new ArrayList<>();
//             LinkedHashMap<String, String> resultMap = null;
//             if (isJsonFile(parameterFile)) {
//                 resultMap = StoreSdk.getInstance().paramApi().parseDownloadParamJsonWithOrder(parameterFile);
//             } else {
//                 resultMap = StoreSdk.getInstance().paramApi().parseDownloadParamXmlWithOrder(parameterFile);
//             }
//             if (resultMap != null && resultMap.size() > 0) {
//                 // Convert result map to list for ListView display.
//                 for (Map.Entry<String, String> entry : resultMap.entrySet()) {
//                     HashMap<String, Object> map = new HashMap<>();
//                     map.put("label", entry.getKey());
//                     map.put("value", entry.getValue());
//                     datalist.add(map);
//                 }
//             }
//             return datalist;

//         } catch (JsonParseException | NotInitException | ParseXMLException e) {
//             e.printStackTrace();
//         }

//         return null;
//     }

//     private boolean isJsonFile(File parameterFile) {
//         if (parameterFile == null) {
//             return false;
//         }
//         try {
//             String jsonStr = FileUtils.readFileToString(parameterFile, StandardCharsets.UTF_8);
//             JsonElement jsonElement = JsonParser.parseString(jsonStr);
//             return true;
//         } catch (JsonSyntaxException | IOException e) {
//             return false;
//         }
//     }
// }

package com.lilno.heartbeat;

import android.app.IntentService;
import android.content.Intent;
import android.os.Handler;
import android.os.IBinder;
import android.os.Looper;
import android.util.Log;

import androidx.annotation.Nullable;

import com.google.gson.Gson;
import com.google.gson.JsonElement;
import com.google.gson.JsonParseException;
import com.google.gson.JsonParser;
import com.google.gson.JsonSyntaxException;
import com.pax.market.android.app.sdk.StoreSdk;
import com.pax.market.api.sdk.java.base.constant.ResultCode;
import com.pax.market.api.sdk.java.base.dto.DownloadResultObject;
import com.pax.market.api.sdk.java.base.exception.NotInitException;
import com.pax.market.api.sdk.java.base.exception.ParseXMLException;

import org.apache.commons.io.FileUtils;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.FlutterEngineCache;
import io.flutter.embedding.engine.dart.DartExecutor;
import io.flutter.plugin.common.MethodChannel;

public class DownloadParamService extends IntentService {

    private static final String TAG = DownloadParamService.class.getSimpleName();
    private static final String CHANNEL = "com.lilno.heartbeat/params";
    private static final String PARAM_FILE_NAME = "access_param.p";
    private static final String PARAM_JSON_NAME = "params.json";
    private static final SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");

    public static String saveFilePath;

    public DownloadParamService() {
        super("DownloadParamService");
    }

    @Nullable
    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public void onCreate() {
        super.onCreate();
        NotificationUtils.startForeground(this, "Downloading parameters", "Please wait...");
        initializeFlutterEngine();
    }

    @Override
    protected void onHandleIntent(@Nullable Intent intent) {
        saveFilePath = getFilesDir() + "/";
        Log.i(TAG, "Save file path: " + saveFilePath);
        downloadParameters();
    }

    private void initializeFlutterEngine() {
        FlutterEngine flutterEngine = new FlutterEngine(this);
        flutterEngine.getDartExecutor().executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault());
        FlutterEngineCache.getInstance().put("my_engine_id", flutterEngine);
    }

    private void downloadParameters() {
        try {
            Log.i(TAG, "Calling SDK API to download parameters");
            DownloadResultObject downloadResult = StoreSdk.getInstance().paramApi().downloadParamToPath(getApplication().getPackageName(), BuildConfig.VERSION_CODE, saveFilePath);

            if (downloadResult != null && downloadResult.getBusinessCode() == ResultCode.SUCCESS.getCode()) {
                Log.i(TAG, "Download successful");
                sendParamsToFlutterApp();
            } else {
                String errorMessage = downloadResult != null ? downloadResult.getMessage() : "Unknown error";
                Log.e(TAG, "ErrorCode: " + (downloadResult != null ? downloadResult.getBusinessCode() : "N/A") + " ErrorMessage: " + errorMessage);
                sendFailureToFlutterApp(errorMessage);
            }
        } catch (NotInitException e) {
            Log.e(TAG, "SDK not initialized", e);
            sendFailureToFlutterApp("SDK not initialized");
        }
    }

    private void sendParamsToFlutterApp() {
        File parameterFile = getDisplayFile();
        if (parameterFile == null) {
            Log.e(TAG, "Parameter file not found");
            sendFailureToFlutterApp("Download file not found");
            return;
        }

        List<Map<String, Object>> dataList = getParameters(parameterFile);
        if (dataList != null) {
            logParameters(dataList);
            sendToFlutter(dataList, "sendData");
        } else {
            Log.e(TAG, "Failed to parse parameters");
            sendFailureToFlutterApp("Failed to parse parameters");
        }
    }

    private void logParameters(List<Map<String, Object>> dataList) {
        for (Map<String, Object> param : dataList) {
            Log.i(TAG, "Parameter: " + param.get("label") + " = " + param.get("value"));
        }
    }

    private void sendToFlutter(Object data, String method) {
        FlutterEngine flutterEngine = FlutterEngineCache.getInstance().get("my_engine_id");
        if (flutterEngine != null) {
            Handler mainHandler = new Handler(Looper.getMainLooper());
            mainHandler.post(() -> new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL).invokeMethod(method, data));
        } else {
            Log.e(TAG, "FlutterEngine not found in cache");
        }
    }

    private void sendFailureToFlutterApp(String errorMessage) {
        sendToFlutter(errorMessage, "sendFailure");
    }

    @Nullable
    private File getDisplayFile() {
        File[] files = new File(saveFilePath).listFiles();
        if (files != null) {
            for (File file : files) {
                if (PARAM_FILE_NAME.equals(file.getName())) {
                    return file;
                }
            }
        }
        return null;
    }

    @Nullable
    private List<Map<String, Object>> getParameters(File parameterFile) {
        try {
            LinkedHashMap<String, String> resultMap = isJsonFile(parameterFile)
                    ? StoreSdk.getInstance().paramApi().parseDownloadParamJsonWithOrder(parameterFile)
                    : StoreSdk.getInstance().paramApi().parseDownloadParamXmlWithOrder(parameterFile);

            List<Map<String, Object>> dataList = new ArrayList<>();
            if (resultMap != null) {
                for (Map.Entry<String, String> entry : resultMap.entrySet()) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("label", entry.getKey());
                    map.put("value", entry.getValue());
                    dataList.add(map);
                }
            }
            return dataList;
        } catch (JsonParseException | NotInitException | ParseXMLException e) {
            Log.e(TAG, "Error parsing parameters", e);
        }
        return null;
    }

    private boolean isJsonFile(File parameterFile) {
        try {
            String content = FileUtils.readFileToString(parameterFile, StandardCharsets.UTF_8);
            JsonParser.parseString(content);
            return true;
        } catch (IOException | JsonSyntaxException e) {
            return false;
        }
    }
}
