package com.example.patients.data.repository

import com.example.patients.data.model.Patient
import com.example.patients.data.model.PatientRequest
import com.example.patients.data.remote.PatientApi
import kotlinx.serialization.json.Json
import retrofit2.HttpException

class PatientRepository(
    private val api: PatientApi,
    json: Json
) : BaseRepository(json) {

    // statut = null -> tous les patients (exercice 2 : filtre)
    suspend fun getPatients(statut: String? = null): Result<List<Patient>> =
        safeCall { api.getPatients(statut) }

    suspend fun createPatient(request: PatientRequest): Result<Patient> =
        safeCall { api.createPatient(request) }

    // Exercice 1 : modifier un patient (PUT)
    suspend fun updatePatient(id: String, request: PatientRequest): Result<Patient> =
        safeCall { api.updatePatient(id, request) }

    suspend fun deletePatient(id: String): Result<Unit> = safeCall {
        val response = api.deletePatient(id)
        if (!response.isSuccessful) throw HttpException(response)
    }
}
