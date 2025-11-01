"""fal.ai API integration service."""

import asyncio
import base64
from typing import Dict, Any, Optional
import httpx

from app.core.config import get_settings
from app.core.exceptions import FalAPIException

settings = get_settings()


class FalService:

    def __init__(self):
        self.api_key = settings.fal_api_key
        # Use synchronous endpoint for direct results (no polling needed)
        self.base_url = "https://fal.run"
        self.timeout = settings.fal_timeout
        
        # Model endpoint from config (nano-banana/edit for true image-to-image editing)
        # See: https://fal.ai/models/fal-ai/nano-banana/edit
        self.model_endpoint = settings.fal_model

    def _get_headers(self) -> Dict[str, str]:
        return {
            "Authorization": f"Key {self.api_key}",
            "Content-Type": "application/json"
        }

    async def _image_to_base64_url(self, image_path: str) -> str:
       
        with open(image_path, "rb") as f:
            image_data = f.read()
        
        ext = image_path.split(".")[-1].lower()
        mime_type = f"image/{ext}" if ext in ["jpg", "jpeg", "png", "webp"] else "image/jpeg"
        
        base64_data = base64.b64encode(image_data).decode()
        return f"data:{mime_type};base64,{base64_data}"

    async def submit_edit_job(
        self,
        image_path: str,
        prompt: str,
        **kwargs
    ) -> Dict[str, Any]:
       
        try:
            image_url = await self._image_to_base64_url(image_path)
            
            
            payload = {
                "prompt": prompt, 
                "image_urls": [image_url], 
                "num_images": 1,
                "output_format": "jpeg",
            }
            

            async with httpx.AsyncClient(timeout=self.timeout) as client:
                url = f"{self.base_url}/{self.model_endpoint}"
              
                
                response = await client.post(
                    url,
                    headers=self._get_headers(),
                    json=payload
                )

                
                if response.status_code not in [200, 201]:
                    raise FalAPIException(
                        f"API returned status {response.status_code}",
                        details={
                            "response": response.text,
                            "status": response.status_code,
                            "url": url,
                        }
                    )

                result = response.json()
              
                return result

        except httpx.TimeoutException:
            raise FalAPIException("Request timeout")
        except httpx.RequestError as e:
            raise FalAPIException(f"Request error: {str(e)}")
        except FalAPIException:
            raise
        except Exception as e:
            raise FalAPIException(f"Unexpected error: {str(e)}")

    async def get_job_status(
        self, 
        request_id: str, 
        status_url: Optional[str] = None
    ) -> Dict[str, Any]:
        
        try:
            async with httpx.AsyncClient(timeout=30.0) as client:
                if status_url:
                    url = status_url
                else:
                    url = f"{self.base_url}/{self.model_endpoint}/requests/{request_id}/status"
                
                response = await client.get(
                    url,
                    headers=self._get_headers()
                )

                if response.status_code == 404:
                    raise FalAPIException(
                        f"Request ID '{request_id}' not found",
                        details={"request_id": request_id}
                    )

                if response.status_code != 200:
                    raise FalAPIException(
                        f"API returned status {response.status_code}",
                        details={"response": response.text, "status": response.status_code}
                    )

                return response.json()

        except httpx.TimeoutException:
            raise FalAPIException("Request timeout")
        except httpx.RequestError as e:
            raise FalAPIException(f"Request error: {str(e)}")
        except FalAPIException:
            raise
        except Exception as e:
            raise FalAPIException(f"Unexpected error: {str(e)}")

    async def wait_for_completion(
        self,
        request_id: str,
        status_url: Optional[str] = None,
        poll_interval: int = 2,
        max_wait_time: int = None
    ) -> Dict[str, Any]:
       
        max_wait = max_wait_time or self.timeout
        elapsed = 0

        while elapsed < max_wait:
            status_response = await self.get_job_status(request_id, status_url=status_url)
            
            if not status_url and "status_url" in status_response:
                status_url = status_response.get("status_url")
            
          
            
            status = status_response.get("status")
            
            if status == "COMPLETED":
                if "images" in status_response or "image" in status_response:
                    return status_response
                
             
                if "images" in status_response:
                    return status_response
                if "image" in status_response:
                    return status_response
                
              
                response_url = status_response.get("response_url")
                if response_url:
                    try:
                        async with httpx.AsyncClient(timeout=30.0) as client:
                            result_response = await client.get(
                                response_url,
                                headers=self._get_headers()
                            )
                            
                            if result_response.status_code == 200:
                                result_data = result_response.json()
                                
                                if "images" in result_data or "image" in result_data:
                                    return result_data
                                if isinstance(result_data, dict) and "data" in result_data:
                                    data = result_data["data"]
                                    if "images" in data or "image" in data:
                                        return data
                                    return data
                                return result_data
                            elif result_response.status_code == 422:
                                
                                response_url_base = "/".join(response_url.split("/")[:-2])  # Remove /requests/{id}
                                result_url_v1 = f"{response_url_base}/requests/{request_id}/result"
                                
                                result_response_v1 = await client.get(
                                    result_url_v1,
                                    headers=self._get_headers()
                                )
                                if result_response_v1.status_code == 200:
                                    result_data_v1 = result_response_v1.json()
                                    return result_data_v1.get("data", result_data_v1)
                                
                                result_url_v2 = f"{self.base_url}/{self.model_endpoint}/requests/{request_id}/result"
                                result_response_v2 = await client.get(
                                    result_url_v2,
                                    headers=self._get_headers()
                                )
                                if result_response_v2.status_code == 200:
                                    result_data_v2 = result_response_v2.json()
                                    return result_data_v2.get("data", result_data_v2)
                                
                    except Exception as e:
                        print(f"🔍 Error fetching result: {str(e)}")  
                
                logs = status_response.get("logs")
                if logs:
                    print(f"🔍 Checking logs for result: {str(logs)[:500]}")  # Debug log
                
                # Last resort: return status_response and let caller handle it
                print(f"🔍 No result found via result endpoint, status_response will be returned")  # Debug log
                
                print(f"🔍 No result found in any location, returning status_response")  # Debug log
                return status_response
                
            elif status in ["FAILED", "CANCELLED"]:
                error = status_response.get("error", "Unknown error")
                raise FalAPIException(
                    f"Job {status.lower()}: {error}",
                    details=status_response
                )
            
            await asyncio.sleep(poll_interval)
            elapsed += poll_interval

        raise FalAPIException(
            f"Job timeout after {max_wait} seconds",
            details={"request_id": request_id}
        )

    async def edit_image_sync(
        self,
        image_path: str,
        prompt: str,
        **kwargs
    ) -> str:
       
        submit_response = await self.submit_edit_job(image_path, prompt, **kwargs)
        request_id = submit_response.get("request_id")
        status_url = submit_response.get("status_url") 
        
        if not request_id:
            raise FalAPIException(
                "No request_id in response",
                details=submit_response
            )

        result = await self.wait_for_completion(request_id, status_url=status_url)
        
       
        if "images" in result:
            images = result.get("images", [])
            if images:
                return images[0].get("url")
        elif "image" in result:
            image = result.get("image", {})
            if image:
                return image.get("url")
        
        raise FalAPIException(
            "No image URL in result",
            details=result
        )

