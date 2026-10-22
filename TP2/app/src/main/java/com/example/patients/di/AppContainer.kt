package com.example.patients.di

import com.example.patients.data.remote.PatientApi
import com.example.patients.data.repository.ConsultationRepository
import com.example.patients.data.repository.PatientRepository
import kotlinx.serialization.json.Json
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Retrofit
import retrofit2.converter.kotlinx.serialization.asConverterFactory
import java.util.concurrent.TimeUnit

// Émulateur : 10.0.2.2 (Node.js TP1 sur le port 5001 du Mac)
private const val BASE_URL = "http://10.0.2.2:5001/api/"

class AppContainer {

    // Options de sérialisation assouplies pour tolérer les variations de réponses API
    private val json = Json {
        ignoreUnknownKeys = true
        coerceInputValues = true
        isLenient = true
        explicitNulls = false
    }

    // Affiche chaque requête et réponse dans Logcat (filtre : okhttp)
    private val okHttpClient = OkHttpClient.Builder()
        .addInterceptor { chain ->
            val request = chain.request().newBuilder()
                .header("User-Agent", "Mozilla/5.0 (Linux; Android 14; Mobile)")
                .header("Accept", "application/json")
                .header("ngrok-skip-browser-warning", "true")
                .header("bypass-tunnel-reminder", "true")
                .build()
            chain.proceed(request)
        }
        .addInterceptor(HttpLoggingInterceptor().apply {
            level = HttpLoggingInterceptor.Level.BODY
        })
        .connectTimeout(10, TimeUnit.SECONDS)
        .readTimeout(10, TimeUnit.SECONDS)
        .writeTimeout(10, TimeUnit.SECONDS)
        .build()

    private val retrofit = Retrofit.Builder()
        .baseUrl(BASE_URL)
        .client(okHttpClient)
        .addConverterFactory(json.asConverterFactory("application/json".toMediaType()))
        .build()

    private val patientApi: PatientApi = retrofit.create(PatientApi::class.java)

    val patientRepository = PatientRepository(patientApi, json)

    // Exercice 3
    val consultationRepository = ConsultationRepository(patientApi, json)
}

