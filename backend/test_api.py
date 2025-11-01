"""
Test script for the API endpoints.

Usage:
    python test_api.py
"""

import requests
import time
from pathlib import Path


BASE_URL = "http://localhost:8000"


def test_health():
    """Test health endpoint."""
    print("\n=== Testing Health Endpoint ===")
    response = requests.get(f"{BASE_URL}/api/health")
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    return response.status_code == 200


def test_create_job(image_path: str, prompt: str):
    """Test job creation."""
    print("\n=== Testing Job Creation ===")
    
    if not Path(image_path).exists():
        print(f"❌ Image file not found: {image_path}")
        return None
    
    with open(image_path, "rb") as f:
        files = {"image": f}
        data = {"prompt": prompt}
        
        response = requests.post(
            f"{BASE_URL}/api/jobs",
            files=files,
            data=data
        )
    
    print(f"Status: {response.status_code}")
    
    if response.status_code == 201:
        job_data = response.json()
        print(f"Job created successfully!")
        print(f"Job ID: {job_data['id']}")
        print(f"Status: {job_data['status']}")
        return job_data['id']
    else:
        print(f"❌ Failed: {response.text}")
        return None


def test_get_job(job_id: str):
    """Test getting job status."""
    print(f"\n=== Testing Get Job: {job_id} ===")
    response = requests.get(f"{BASE_URL}/api/jobs/{job_id}")
    
    print(f"Status: {response.status_code}")
    
    if response.status_code == 200:
        job_data = response.json()
        print(f"Job Status: {job_data['status']}")
        print(f"Prompt: {job_data['prompt']}")
        
        if job_data.get('result_image_url'):
            print(f"✅ Result Image: {job_data['result_image_url']}")
        
        if job_data.get('error_message'):
            print(f"❌ Error: {job_data['error_message']}")
        
        return job_data
    else:
        print(f"❌ Failed: {response.text}")
        return None


def test_list_jobs():
    """Test listing all jobs."""
    print("\n=== Testing List Jobs ===")
    response = requests.get(f"{BASE_URL}/api/jobs?page=1&page_size=10")
    
    print(f"Status: {response.status_code}")
    
    if response.status_code == 200:
        data = response.json()
        print(f"Total jobs: {data['total']}")
        print(f"Jobs on this page: {len(data['jobs'])}")
        return data
    else:
        print(f"❌ Failed: {response.text}")
        return None


def test_job_stats():
    """Test job statistics."""
    print("\n=== Testing Job Statistics ===")
    response = requests.get(f"{BASE_URL}/api/jobs/stats/summary")
    
    print(f"Status: {response.status_code}")
    
    if response.status_code == 200:
        stats = response.json()
        print(f"Statistics: {stats}")
        return stats
    else:
        print(f"❌ Failed: {response.text}")
        return None


def poll_job_until_complete(job_id: str, max_wait: int = 300):
    """Poll job status until completion."""
    print(f"\n=== Polling Job Until Complete ===")
    start_time = time.time()
    
    while time.time() - start_time < max_wait:
        job_data = test_get_job(job_id)
        
        if not job_data:
            return None
        
        status = job_data['status']
        
        if status == 'completed':
            print("\n✅ Job completed successfully!")
            print(f"Result: {job_data['result_image_url']}")
            return job_data
        elif status == 'failed':
            print("\n❌ Job failed!")
            print(f"Error: {job_data.get('error_message')}")
            return job_data
        else:
            print(f"⏳ Status: {status} - waiting 5 seconds...")
            time.sleep(5)
    
    print("\n⏰ Timeout waiting for job completion")
    return None


def main():
    """Run all tests."""
    print("=" * 60)
    print("API Testing Script")
    print("=" * 60)
    
    # Test health
    if not test_health():
        print("\n❌ Server not responding. Make sure it's running on", BASE_URL)
        return
    
    # Test list jobs
    test_list_jobs()
    
    # Test job stats
    test_job_stats()
    
    # Test job creation (you need to provide an image)
    print("\n" + "=" * 60)
    print("To test job creation, provide an image path:")
    print("Example: python test_api.py --image test.jpg --prompt 'make it colorful'")
    print("=" * 60)


if __name__ == "__main__":
    import sys
    
    # Simple argument parsing
    if "--image" in sys.argv:
        image_idx = sys.argv.index("--image")
        image_path = sys.argv[image_idx + 1]
        
        prompt_idx = sys.argv.index("--prompt") if "--prompt" in sys.argv else None
        prompt = sys.argv[prompt_idx + 1] if prompt_idx else "make this image beautiful"
        
        # Test full workflow
        test_health()
        job_id = test_create_job(image_path, prompt)
        
        if job_id:
            # Poll until complete
            poll_job_until_complete(job_id)
            
            # Show all jobs
            test_list_jobs()
            test_job_stats()
    else:
        main()

