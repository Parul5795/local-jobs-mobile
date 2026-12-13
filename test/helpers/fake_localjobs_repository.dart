import 'package:dio/dio.dart';
import 'package:local_jobs_mobile/core/network/api_exceptions.dart';
import 'package:local_jobs_mobile/features/localjobs/data/localjobs_api_service.dart';
import 'package:local_jobs_mobile/features/localjobs/data/localjobs_repository.dart';
import 'package:local_jobs_mobile/features/localjobs/models/localjobs_models.dart';
import 'package:local_jobs_mobile/features/localjobs/models/localjobs_requests.dart';

class FakeLocalJobsRepository extends LocalJobsRepository {
  FakeLocalJobsRepository() : super(LocalJobsApiService(Dio()));
  JobPost job = JobPost(
    id: 'job-1',
    title: 'Family Driver Needed',
    description: 'Local driving work',
    salary: 20000,
    categoryId: 1,
    categoryName: 'Driver',
    cityId: 1,
    cityName: 'Pune',
    cityState: 'Maharashtra',
    userId: 'test-',
    userName: 'Local family',
    isActive: true,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
    workType: 'Full-time',
    experienceRequirement: 'Any experience',
    paymentPeriod: 'Monthly',
    startDate: null,
    status: 'Active',
    contactPersonName: 'Asha',
    contactMobileNumber: '9876543210',
    allowPhoneCall: true,
    allowWhatsApp: true,
  );
  final List<JobPost> ownJobs = [];
  final List<ClassifiedAd> ownAds = [];
  final List<ClassifiedAd> publicAds = [];
  JobWriteRequest? lastJobUpdateRequest;
  AdWriteRequest? lastAdUpdateRequest;
  String? lastUpdatedAdId, lastDeactivatedAdId;
  String? lastContactJobId, lastContactAdId, lastContactMethod;
  String contactActionPhone = '9876543210';
  ApiException? contactActionError;
  int myAdsCallCount = 0;
  final worker = WorkerProfile(
    userId: 'worker-1',
    name: 'Rajesh Kumar',
    categoryId: 1,
    categoryName: 'Driver',
    cityId: 1,
    cityName: 'Pune',
    cityState: 'Maharashtra',
    isFresher: false,
    experienceYears: 5,
    experienceDetails: 'Local driving',
    skills: 'City routes',
    interests: 'Personal driver',
    availability: 'Available',
    about: 'Experienced local driver',
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
    contactCount: 24,
  );
  @override
  Future<List<LookupItem>> getCategories() async => const [
    LookupItem(id: 1, name: 'Driver'),
    LookupItem(id: 2, name: 'Maid'),
  ];
  @override
  Future<List<CityItem>> getCities() async => const [
    CityItem(id: 1, name: 'Pune', state: 'Maharashtra'),
  ];
  @override
  Future<List<LookupItem>> getAdCategories() async => const [
    LookupItem(id: 1, name: 'Jobs/Work'),
    LookupItem(id: 2, name: 'Services'),
  ];
  @override
  Future<PagedResult<JobPost>> getJobs({
    String? keyword,
    int? categoryId,
    int? cityId,
    String? area,
    String? workType,
    String? experienceRequirement,
    String? paymentPeriod,
    int page = 1,
    int pageSize = 20,
  }) async {
    final matched =
        job.isActive &&
        (keyword == null ||
            keyword.isEmpty ||
            job.title.toLowerCase().contains(keyword.toLowerCase()));
    return PagedResult(
      items: matched ? [job] : [],
      page: page,
      pageSize: pageSize,
      totalCount: matched ? 1 : 0,
      totalPages: matched ? 1 : 0,
    );
  }

  @override
  Future<JobPost> getJob(String id) async {
    if (job.id == id && job.isActive) return job;
    throw StateError('Job not found');
  }

  @override
  Future<PagedResult<JobPost>> getMyJobs({
    int page = 1,
    int pageSize = 20,
  }) async => PagedResult(
    items: ownJobs,
    page: page,
    pageSize: pageSize,
    totalCount: ownJobs.length,
    totalPages: ownJobs.isEmpty ? 0 : 1,
  );

  @override
  Future<JobPost> updateJob(String id, JobWriteRequest request) async {
    lastJobUpdateRequest = request;
    final current = ownJobs.where((item) => item.id == id).firstOrNull ?? job;
    final updated = JobPost(
      id: current.id,
      title: request.title,
      description: request.description,
      salary: request.salary,
      categoryId: request.categoryId,
      categoryName: current.categoryName,
      cityId: request.cityId,
      cityName: current.cityName,
      cityState: current.cityState,
      userId: current.userId,
      userName: current.userName,
      isActive: request.isActive ?? current.isActive,
      createdAt: current.createdAt,
      updatedAt: DateTime.now().toUtc(),
      workType: request.workType,
      experienceRequirement: request.experienceRequirement,
      paymentPeriod: request.paymentPeriod,
      startDate: request.startDate,
      status: request.isActive == true ? 'Active' : 'Inactive',
      area: request.area,
      contactPersonName: request.contactPersonName,
      contactMobileNumber: request.contactMobileNumber,
      allowPhoneCall: request.allowPhoneCall,
      allowWhatsApp: request.allowWhatsApp,
    );
    if (job.id == id) job = updated;
    final index = ownJobs.indexWhere((item) => item.id == id);
    if (index >= 0) ownJobs[index] = updated;
    return updated;
  }

  @override
  Future<void> deactivateJob(String id) async {
    final current = ownJobs.where((item) => item.id == id).firstOrNull ?? job;
    await updateJob(
      id,
      JobWriteRequest(
        title: current.title,
        description: current.description,
        salary: current.salary,
        categoryId: current.categoryId,
        cityId: current.cityId,
        area: current.area,
        workType: current.workType,
        experienceRequirement: current.experienceRequirement,
        paymentPeriod: current.paymentPeriod,
        startDate: current.startDate,
        isActive: false,
      ),
    );
  }

  @override
  Future<PagedResult<WorkerSearchResult>> searchWorkers({
    int? categoryId,
    int? cityId,
    String? area,
    bool? isFresher,
    String? keyword,
    int page = 1,
    int pageSize = 20,
  }) async => PagedResult(
    items: [WorkerSearchResult(worker)],
    page: page,
    pageSize: pageSize,
    totalCount: 1,
    totalPages: 1,
  );
  @override
  Future<PagedResult<ClassifiedAd>> getAds({
    int? cityId,
    int? adCategoryId,
    String? area,
    String? keyword,
    int page = 1,
    int pageSize = 20,
  }) async {
    final results = publicAds.where((ad) => ad.isActive).where((ad) {
      return keyword == null ||
          keyword.isEmpty ||
          ad.title.toLowerCase().contains(keyword.toLowerCase());
    }).toList();
    return PagedResult(
      items: results,
      page: page,
      pageSize: pageSize,
      totalCount: results.length,
      totalPages: results.isEmpty ? 0 : 1,
    );
  }

  @override
  Future<ClassifiedAd> getAd(String id) async {
    final ad = publicAds.where((item) => item.id == id).firstOrNull;
    if (ad != null && ad.isActive) return ad;
    throw StateError('Ad not found');
  }

  @override
  Future<ListingContactActionResult> contactJob(
    String id,
    String method,
  ) async {
    lastContactJobId = id;
    lastContactMethod = method;
    if (contactActionError case final error?) throw error;
    return ListingContactActionResult(contactMobileNumber: contactActionPhone);
  }

  @override
  Future<ListingContactActionResult> contactAd(String id, String method) async {
    lastContactAdId = id;
    lastContactMethod = method;
    if (contactActionError case final error?) throw error;
    return ListingContactActionResult(contactMobileNumber: contactActionPhone);
  }

  @override
  Future<ClassifiedAd> updateAd(String id, AdWriteRequest request) async {
    lastUpdatedAdId = id;
    lastAdUpdateRequest = request;
    final current =
        ownAds.where((item) => item.id == id).firstOrNull ??
        publicAds.where((item) => item.id == id).firstOrNull;
    if (current == null) throw StateError('Ad not found');
    final updated = ClassifiedAd(
      id: current.id,
      title: request.title,
      description: request.description,
      categoryId: request.adCategoryId,
      categoryName: current.categoryName,
      cityId: request.cityId,
      cityName: current.cityName,
      cityState: current.cityState,
      price: request.price,
      userId: current.userId,
      userName: current.userName,
      isActive: request.isActive ?? current.isActive,
      createdAt: current.createdAt,
      updatedAt: DateTime.now().toUtc(),
      area: request.area,
      imageUrls: request.imageUrls,
      contactPersonName: request.contactPersonName,
      contactMobileNumber: request.contactMobileNumber,
      allowPhoneCall: request.allowPhoneCall,
      allowWhatsApp: request.allowWhatsApp,
    );
    final ownIndex = ownAds.indexWhere((item) => item.id == id);
    if (ownIndex >= 0) ownAds[ownIndex] = updated;
    final publicIndex = publicAds.indexWhere((item) => item.id == id);
    if (publicIndex >= 0) publicAds[publicIndex] = updated;
    return updated;
  }

  @override
  Future<void> deactivateAd(String id) async {
    lastDeactivatedAdId = id;
    final current =
        ownAds.where((item) => item.id == id).firstOrNull ??
        publicAds.where((item) => item.id == id).firstOrNull;
    if (current == null) throw StateError('Ad not found');
    final updated = current.copyWith(isActive: false);
    final ownIndex = ownAds.indexWhere((item) => item.id == id);
    if (ownIndex >= 0) ownAds[ownIndex] = updated;
    final publicIndex = publicAds.indexWhere((item) => item.id == id);
    if (publicIndex >= 0) publicAds[publicIndex] = updated;
  }

  @override
  Future<PagedResult<ClassifiedAd>> getMyAds({
    int page = 1,
    int pageSize = 20,
  }) async {
    myAdsCallCount++;
    return PagedResult(
      items: ownAds,
      page: page,
      pageSize: pageSize,
      totalCount: ownAds.length,
      totalPages: ownAds.isEmpty ? 0 : 1,
    );
  }

  @override
  Future<WorkerProfile?> getMyWorkerProfile() async => null;
}
