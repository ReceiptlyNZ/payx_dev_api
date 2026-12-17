package com.lilno.heartbeat;

import android.app.Application;
import android.os.RemoteException;
import android.util.Log;
import android.widget.Toast;

import com.pax.market.android.app.sdk.BaseApiService;
import com.pax.market.android.app.sdk.StoreSdk;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.FlutterEngineCache;
import io.flutter.embedding.engine.dart.DartExecutor;

public class BaseApplication extends Application {

    private static final String TAG = BaseApplication.class.getSimpleName();
    private static final String appkey = "LKQ69ABX6VX64003WZNC";
    private static final String appSecret = "945982M3LJ26ZKTL515X8QK5ZHCYREWGVEL14J04";
    private FlutterEngine flutterEngine;
    private boolean isReadyToUpdate = true;

    @Override
    public void onCreate() {
        super.onCreate();
        Log.d(TAG, "Application started: onCreate() invoked.");
        initStoreSdk();
        initFlutterEngine();
    }

    private void initStoreSdk() {
        Log.d(TAG, "Initializing Store SDK with appKey: " + appkey + " and appSecret: " + appSecret);
        StoreSdk.getInstance().init(getApplicationContext(), appkey, appSecret, new BaseApiService.Callback() {
            @Override
            public void initSuccess() {
                Log.i(TAG, "Store SDK initialization succeeded.");
                initInquirer();
            }

            @Override
            public void initFailed(RemoteException e) {
                Log.e(TAG, "Store SDK initialization failed: " + e.getMessage());
                Toast.makeText(getApplicationContext(), 
                    "Cannot get API URL from STORE client. Please install STORE client first.", 
                    Toast.LENGTH_LONG).show();
            }
        });
    }

    private void initFlutterEngine() {
        Log.d(TAG, "Initializing Flutter Engine...");
        flutterEngine = new FlutterEngine(this);
        flutterEngine.getDartExecutor().executeDartEntrypoint(
            DartExecutor.DartEntrypoint.createDefault()
        );
        FlutterEngineCache.getInstance().put("my_engine_id", flutterEngine);
        Log.d(TAG, "Flutter Engine initialized and cached with ID: my_engine_id.");
    }

    public FlutterEngine getFlutterEngine() {
        return flutterEngine;
    }

    private void initInquirer() {
        Log.d(TAG, "Setting up Inquirer for update readiness check.");
        StoreSdk.getInstance().initInquirer(new StoreSdk.Inquirer() {
            @Override
            public boolean isReadyUpdate() {
                Log.i(TAG, "isReadyUpdate called. Current status: " + isReadyToUpdate);
                return isReadyToUpdate;
            }
        });
    }

    public boolean isReadyToUpdate() {
        Log.d(TAG, "Checking isReadyToUpdate. Status: " + isReadyToUpdate);
        return isReadyToUpdate;
    }

    public void setReadyToUpdate(boolean readyToUpdate) {
        isReadyToUpdate = readyToUpdate;
        Log.d(TAG, "setReadyToUpdate called. New status: " + isReadyToUpdate);
        String message = isReadyToUpdate 
            ? getString(R.string.label_ready_to_update) 
            : getString(R.string.label_not_ready_to_update);
        Log.i(TAG, "Ready to update status changed. Displaying Toast: " + message);
        Toast.makeText(getApplicationContext(), message, Toast.LENGTH_SHORT).show();
    }
}
